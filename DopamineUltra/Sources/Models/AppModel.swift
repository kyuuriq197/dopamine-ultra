import SwiftUI
import UIKit

@MainActor
final class AppModel: ObservableObject {
    // MARK: - Preferences

    @Published var language: AppLanguage = .system {
        didSet { defaults.set(language.rawValue, forKey: Keys.language) }
    }
    @Published var appearance: AppearanceMode = .dark {
        didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) }
    }
    @Published var themeKey: String = "default" {
        didSet { defaults.set(themeKey, forKey: Keys.theme) }
    }
    @Published var demoMode: DemoMode = .full {
        didSet { defaults.set(demoMode.rawValue, forKey: Keys.demoMode) }
    }
    @Published var speed: Double = 1.0 {
        didSet { defaults.set(speed, forKey: Keys.speed) }
    }
    @Published var showPercent: Bool = true {
        didSet { defaults.set(showPercent, forKey: Keys.showPercent) }
    }
    @Published var verboseLogs: Bool = false {
        didSet { defaults.set(verboseLogs, forKey: Keys.verboseLogs) }
    }
    @Published var tweakInjection: Bool = true {
        didSet { defaults.set(tweakInjection, forKey: Keys.tweakInjection) }
    }
    @Published var appJITEnabled: Bool = true {
        didSet { defaults.set(appJITEnabled, forKey: Keys.appJIT) }
    }
    @Published var jetsamMultiplier: Double = 3.0 {
        didSet { defaults.set(jetsamMultiplier, forKey: Keys.jetsam) }
    }
    @Published private(set) var selectedManagers: Set<String> = [] {
        didSet { defaults.set(selectedManagers.sorted(), forKey: Keys.managers) }
    }
    @Published private(set) var runHistory: [RunRecord] = [] {
        didSet { persistHistory() }
    }

    // MARK: - Session state

    @Published private(set) var isLaunchPresented = true
    @Published private(set) var simulationState: SimulationState = .idle
    @Published private(set) var progress: Double = 0
    @Published private(set) var logs: [LogEntry] = []
    @Published private(set) var rootState: ComponentState = .idle
    @Published private(set) var bootstrapState: ComponentState = .idle
    @Published private(set) var environmentState: ComponentState = .idle
    @Published private(set) var isJailbroken = false
    @Published private(set) var jailbrokenAt: Date?
    @Published private(set) var lastFailureMessage: String?
    @Published private(set) var failureStageKey: String?
    @Published private(set) var showPackageManagerPicker = false
    @Published private(set) var sheet: AppSheet?
    @Published private(set) var alert: AppAlert?
    @Published private(set) var transientAction: TransientAction?
    @Published private(set) var toast: ToastItem?

    // MARK: - Constants

    let appVersion: String
    let appBuild: String

    // MARK: - Private state

    private let defaults = UserDefaults.standard
    private var startAfterPackageSelection = false
    private var failureConsumed = false
    private var startedAt: Date?
    private var simulationTask: Task<Void, Never>?
    private var toastTask: Task<Void, Never>?
    private var transientTask: Task<Void, Never>?

    private enum Keys {
        static let language = "du.language"
        static let appearance = "du.appearance"
        static let theme = "du.themeKey"
        static let demoMode = "du.demoMode"
        static let speed = "du.speed"
        static let showPercent = "du.showPercent"
        static let verboseLogs = "du.verboseLogs"
        static let tweakInjection = "du.tweakInjection"
        static let appJIT = "du.appJIT"
        static let jetsam = "du.jetsam"
        static let managers = "du.managers"
        static let history = "du.history"
    }

    init() {
        let bundle = Bundle.main
        appVersion = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "4.1"
        appBuild = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"

        if let raw = defaults.string(forKey: Keys.language),
           let value = AppLanguage(rawValue: raw) {
            language = value
        }
        if let raw = defaults.string(forKey: Keys.appearance),
           let value = AppearanceMode(rawValue: raw) {
            appearance = value
        }
        if let raw = defaults.string(forKey: Keys.theme), DopamineTheme.all.contains(where: { $0.key == raw }) {
            themeKey = raw
        }
        if let raw = defaults.string(forKey: Keys.demoMode),
           let value = DemoMode(rawValue: raw) {
            demoMode = value
        }
        if defaults.object(forKey: Keys.speed) != nil {
            speed = min(max(defaults.double(forKey: Keys.speed), 0.5), 2.0)
        }
        if defaults.object(forKey: Keys.showPercent) != nil {
            showPercent = defaults.bool(forKey: Keys.showPercent)
        }
        if defaults.object(forKey: Keys.verboseLogs) != nil {
            verboseLogs = defaults.bool(forKey: Keys.verboseLogs)
        }
        if defaults.object(forKey: Keys.tweakInjection) != nil {
            tweakInjection = defaults.bool(forKey: Keys.tweakInjection)
        }
        if defaults.object(forKey: Keys.appJIT) != nil {
            appJITEnabled = defaults.bool(forKey: Keys.appJIT)
        }
        if defaults.object(forKey: Keys.jetsam) != nil {
            jetsamMultiplier = min(max(defaults.double(forKey: Keys.jetsam), 1.0), 4.0)
        }
        if let storedManagers = defaults.array(forKey: Keys.managers) as? [String] {
            let valid = Set(storedManagers.filter { key in
                PackageManagerOption.all.contains(where: { $0.id == key })
            })
            selectedManagers = valid
        }
        if let data = defaults.data(forKey: Keys.history),
           let history = try? JSONDecoder().decode([RunRecord].self, from: data) {
            runHistory = Array(history.prefix(8))
        }

        #if DEBUG
        configureDebugPreviewIfNeeded()
        #endif
    }

    #if DEBUG
    /// Drives deterministic screenshots from CI via `-duPreview <name>`.
    /// This code is compiled only into Debug builds and never modifies the device.
    private func configureDebugPreviewIfNeeded() {
        guard let raw = UserDefaults.standard.string(forKey: "duPreview") else { return }

        language = raw.hasSuffix("-en") ? .english : .russian
        var name = raw
            .replacingOccurrences(of: "-ru", with: "")
            .replacingOccurrences(of: "-en", with: "")
        appearance = name.contains("light") ? .light : .dark
        name = name
            .replacingOccurrences(of: "-light", with: "")
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))

        switch name {
        case "launch":
            break
        case "main":
            configureReadyPreview()
        case "settings":
            configureReadyPreview()
            sheet = .settings
        case "credits":
            configureReadyPreview()
            sheet = .credits
        case "environment":
            configureReadyPreview()
            sheet = .environment
        case "package":
            isLaunchPresented = false
            selectedManagers = []
            rootState = .idle
            bootstrapState = .idle
            environmentState = .idle
            showPackageManagerPicker = true
        case "sim":
            configureSimulationPreview(failed: false)
        case "failure":
            configureSimulationPreview(failed: true)
        case "success":
            configureSuccessPreview()
        default:
            break
        }
    }

    private func configureReadyPreview() {
        if selectedManagers.isEmpty {
            selectedManagers.insert(PackageManagerOption.all[0].id)
        }
        isLaunchPresented = false
        isJailbroken = true
        jailbrokenAt = Date()
        progress = 100
        logs = []
        lastFailureMessage = nil
        rootState = .ready
        bootstrapState = .ready
        environmentState = .ready
        simulationState = .idle
    }

    private func configureSimulationPreview(failed: Bool) {
        isLaunchPresented = false
        if selectedManagers.isEmpty {
            selectedManagers.insert(PackageManagerOption.all[0].id)
        }
        let steps: [(String, LogState)] = [
            ("log.demoInit", .completed),
            ("log.kernel", .completed),
            ("log.kexploit", .completed),
            ("log.oobpci", .completed),
            ("log.rw", .completed),
            ("log.patch", .completed),
            ("log.pac", .completed),
            ("log.ppl", failed ? .failed : .running)
        ]
        logs = steps.map { LogEntry(text: t($0.0), state: $0.1) }
        progress = 51
        rootState = .ready
        bootstrapState = .idle
        environmentState = failed ? .failed : .idle
        isJailbroken = false
        jailbrokenAt = nil
        if failed {
            failureStageKey = "log.ppl"
            lastFailureMessage = tf("sim.failureMessage", t("log.ppl"))
            simulationState = .failed
        } else {
            failureStageKey = nil
            lastFailureMessage = nil
            simulationState = .running
        }
    }

    private func configureSuccessPreview() {
        isLaunchPresented = false
        if selectedManagers.isEmpty {
            selectedManagers.insert(PackageManagerOption.all[0].id)
        }
        let keys = [
            "log.demoInit", "log.kernel", "log.kexploit", "log.oobpci",
            "log.rw", "log.patch", "log.pac", "log.ppl", "log.env",
            "log.trustcache", "log.managers", "log.reboot", "log.done"
        ]
        logs = keys.map { LogEntry(text: t($0), state: .success) }
        progress = 100
        rootState = .ready
        bootstrapState = .ready
        environmentState = .ready
        isJailbroken = true
        jailbrokenAt = Date()
        failureStageKey = nil
        lastFailureMessage = nil
        simulationState = .succeeded
    }
    #endif

    // MARK: - Localization

    var resolvedLanguageCode: String {
        Localized.effectiveCode(for: language)
    }

    func t(_ key: String) -> String {
        Localized.text(key, languageCode: resolvedLanguageCode)
    }

    func tf(_ key: String, _ arguments: CVarArg...) -> String {
        let locale = Locale(identifier: resolvedLanguageCode == "ru" ? "ru_RU" : "en_US")
        return String(format: t(key), locale: locale, arguments: arguments)
    }

    // MARK: - Computed state

    var theme: DopamineTheme {
        DopamineTheme.theme(for: themeKey)
    }

    var isRunning: Bool {
        simulationState == .running
    }

    var isSimulationVisible: Bool {
        simulationState != .idle
    }

    var hasFailure: Bool {
        lastFailureMessage != nil
    }

    var selectedPackageManagers: [PackageManagerOption] {
        PackageManagerOption.all.filter { selectedManagers.contains($0.id) }
    }

    var selectedManagerSummary: String {
        let names = selectedPackageManagers.map(\.name)
        return names.isEmpty ? t("settings.noManagers") : names.joined(separator: ", ")
    }

    var primaryButtonTitle: String {
        if isJailbroken { return t("main.button.jailbroken") }
        if hasFailure { return t("main.button.retry") }
        return t("main.button.jailbreak")
    }

    func state(for component: SystemComponent) -> ComponentState {
        switch component {
        case .root: return rootState
        case .bootstrap: return bootstrapState
        case .environment: return environmentState
        }
    }

    func statusLabel(for component: SystemComponent) -> String {
        t(state(for: component).labelKey(for: component))
    }

    // MARK: - Launch

    func dismissLaunch() {
        Haptics.light()
        withAnimation(.spring(response: 0.50, dampingFraction: 0.92)) {
            isLaunchPresented = false
        }
    }

    func cycleLanguage() {
        Haptics.light()
        switch language {
        case .system: language = .russian
        case .russian: language = .english
        case .english: language = .system
        }
    }

    func beginSession(mode: DemoMode) {
        demoMode = mode
        clearSession()
        failureConsumed = false

        if mode == .quick {
            if selectedManagers.isEmpty {
                selectedManagers.insert(PackageManagerOption.all[0].id)
            }
            isJailbroken = true
            jailbrokenAt = Date()
            rootState = .ready
            bootstrapState = .ready
            environmentState = .ready
        }

        withAnimation(.spring(response: 0.55, dampingFraction: 0.90)) {
            isLaunchPresented = false
        }
    }

    // MARK: - Sheets and alerts

    func openSheet(_ value: AppSheet) {
        withAnimation(.spring(response: 0.38, dampingFraction: 0.90)) {
            sheet = value
        }
    }

    func closeSheet() {
        withAnimation(.easeInOut(duration: 0.22)) {
            sheet = nil
        }
    }

    func presentAlert(_ value: AppAlert) {
        Haptics.light()
        withAnimation(.easeOut(duration: 0.18)) {
            alert = value
        }
    }

    func dismissAlert() {
        withAnimation(.easeOut(duration: 0.16)) {
            alert = nil
        }
    }

    func requestRespring() {
        guard isJailbroken else {
            showToast(t("toast.needJailbreak"))
            Haptics.warning()
            return
        }
        presentAlert(.respring)
    }

    func requestRebootUserspace() {
        guard isJailbroken else {
            showToast(t("toast.needJailbreak"))
            Haptics.warning()
            return
        }
        presentAlert(.rebootUserspace)
    }

    func requestSimulationCancel() {
        guard isRunning else { return }
        presentAlert(.cancelSimulation)
    }

    func requestSimulationReset() {
        presentAlert(.resetSimulation)
    }

    func requestSettingsReset() {
        presentAlert(.resetSettings)
    }

    func confirmAlert() {
        guard let current = alert else { return }
        alert = nil

        switch current {
        case .cancelSimulation:
            stopRunningSimulation()
            showToast(t("toast.simulationStopped"))
        case .respring:
            performTransient(.respring)
        case .rebootUserspace:
            performTransient(.rebootUserspace)
        case .resetSimulation:
            closeSheet()
            resetSimulation()
        case .resetSettings:
            closeSheet()
            resetAllSettings()
        }
    }

    // MARK: - Package managers

    func requestSimulationStart() {
        guard !isRunning else { return }

        if isJailbroken {
            openSheet(.environment)
            return
        }

        if selectedManagers.isEmpty {
            Haptics.warning()
            startAfterPackageSelection = true
            withAnimation(.spring(response: 0.40, dampingFraction: 0.90)) {
                showPackageManagerPicker = true
            }
            return
        }

        startSimulation(forceSuccess: false)
    }

    func toggleManager(_ key: String) {
        Haptics.light()
        if selectedManagers.contains(key) {
            selectedManagers.remove(key)
        } else {
            selectedManagers.insert(key)
        }
    }

    func finishPackageSelection() {
        guard !selectedManagers.isEmpty else { return }
        Haptics.light()

        let shouldStart = startAfterPackageSelection
        startAfterPackageSelection = false
        withAnimation(.easeInOut(duration: 0.22)) {
            showPackageManagerPicker = false
        }

        if shouldStart {
            Task { [weak self] in
                try? await Task.sleep(nanoseconds: 260_000_000)
                guard let self = self, !Task.isCancelled else { return }
                self.startSimulation(forceSuccess: false)
            }
        }
    }

    func cancelPackageSelection() {
        startAfterPackageSelection = false
        withAnimation(.easeInOut(duration: 0.20)) {
            showPackageManagerPicker = false
        }
    }

    // MARK: - Settings actions

    func applyDemoMode(_ mode: DemoMode) {
        demoMode = mode
        stopSimulationSilently()
        failureConsumed = false
        lastFailureMessage = nil

        if mode == .quick {
            if selectedManagers.isEmpty {
                selectedManagers.insert(PackageManagerOption.all[0].id)
            }
            isJailbroken = true
            jailbrokenAt = Date()
            rootState = .ready
            bootstrapState = .ready
            environmentState = .ready
            showToast(t("settings.appliedQuick"))
        } else {
            showToast(t("settings.appliedMode"))
        }
    }

    func resetSimulation() {
        clearSession()
        failureConsumed = false
        showToast(t("toast.scenarioReset"))
    }

    func resetAllSettings() {
        stopSimulationSilently()
        language = .system
        appearance = .dark
        themeKey = "default"
        demoMode = .full
        speed = 1.0
        showPercent = true
        verboseLogs = false
        tweakInjection = true
        appJITEnabled = true
        jetsamMultiplier = 3.0
        selectedManagers = []
        runHistory = []
        failureConsumed = false
        showToast(t("toast.settingsReset"))
    }

    func retrySimulation() {
        closeSheet()
        startSimulation(forceSuccess: true)
    }

    func runSimulationFromEnvironment() {
        let forceSuccess = hasFailure
        closeSheet()

        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 220_000_000)
            guard let self = self, !Task.isCancelled else { return }
            if forceSuccess {
                self.startSimulation(forceSuccess: true)
            } else {
                self.requestSimulationStart()
            }
        }
    }

    // MARK: - Simulation

    func startSimulation(forceSuccess: Bool) {
        guard !isRunning else { return }
        guard !selectedManagers.isEmpty else {
            requestSimulationStart()
            return
        }

        let isRetry = simulationState == .failed
        if isRetry {
            logs = [LogEntry(text: t("log.retry"), state: .completed)]
        } else {
            logs = []
        }

        progress = 0
        lastFailureMessage = nil
        failureStageKey = nil
        isJailbroken = false
        jailbrokenAt = nil
        rootState = .idle
        bootstrapState = .idle
        environmentState = .idle
        sheet = nil

        let shouldFail = demoMode == .failure && !failureConsumed && !forceSuccess
        let runVerbose = verboseLogs
        let runSpeed = speed
        let begin = Date()
        startedAt = begin

        Haptics.medium()
        withAnimation(.easeInOut(duration: 0.28)) {
            simulationState = .running
        }

        simulationTask?.cancel()
        simulationTask = Task { [weak self] in
            guard let self = self else { return }
            await self.runSimulation(shouldFail: shouldFail,
                                     verbose: runVerbose,
                                     speed: runSpeed,
                                     startedAt: begin)
        }
    }

    func dismissSimulation() {
        switch simulationState {
        case .succeeded:
            withAnimation(.easeInOut(duration: 0.28)) {
                simulationState = .idle
            }
        case .failed:
            withAnimation(.easeInOut(duration: 0.28)) {
                simulationState = .idle
            }
        case .running, .idle:
            break
        }
    }

    private func runSimulation(shouldFail: Bool,
                               verbose: Bool,
                               speed: Double,
                               startedAt: Date) async {
        let script = makeScript(verbose: verbose)

        guard await pause(0.25, speed: speed) else { return }

        for step in script {
            guard !Task.isCancelled else { return }
            if step.verboseOnly && !verbose { continue }

            let entry = LogEntry(text: t(step.key), state: .running)
            withAnimation(.easeOut(duration: 0.25)) {
                logs.append(entry)
                progress = Double(step.percent)
            }

            guard await pause(step.delay, speed: speed) else { return }
            guard !Task.isCancelled else { return }

            if step.failurePoint && shouldFail {
                if let index = logs.firstIndex(where: { $0.id == entry.id }) {
                    logs[index].state = .failed
                }
                progress = Double(step.percent)
                environmentState = .failed
                failureStageKey = step.key
                lastFailureMessage = tf("sim.failureMessage", t(step.key))
                failureConsumed = true
                simulationState = .failed
                recordRun(outcome: .failure, percent: step.percent,
                          duration: Date().timeIntervalSince(startedAt))
                Haptics.error()
                simulationTask = nil
                return
            }

            if let index = logs.firstIndex(where: { $0.id == entry.id }) {
                logs[index].state = .completed
            }
            apply(statusFrom: step)
        }

        guard !Task.isCancelled else { return }

        withAnimation(.easeOut(duration: 0.35)) {
            for index in logs.indices {
                logs[index].state = .success
            }
            logs.append(LogEntry(text: t("log.done"), state: .success))
            progress = 100
            rootState = .ready
            bootstrapState = .ready
            environmentState = .ready
            isJailbroken = true
            jailbrokenAt = Date()
            lastFailureMessage = nil
            failureStageKey = nil
            simulationState = .succeeded
        }

        recordRun(outcome: .success, percent: 100,
                  duration: Date().timeIntervalSince(startedAt))
        Haptics.success()
        simulationTask = nil
    }

    private func makeScript(verbose: Bool) -> [SimulationStep] {
        var steps: [SimulationStep] = [
            SimulationStep(percent: 2, key: "log.demoInit", delay: 0.55),
            SimulationStep(percent: 6, key: "log.kernel", delay: 0.85, root: .working),
            SimulationStep(percent: 9, key: "log.verbose.mount", delay: 0.30, verboseOnly: true),
            SimulationStep(percent: 12, key: "log.kexploit", delay: 0.85),
            SimulationStep(percent: 19, key: "log.oobpci", delay: 0.85),
            SimulationStep(percent: 27, key: "log.rw", delay: 0.90, root: .ready),
            SimulationStep(percent: 35, key: "log.patch", delay: 0.95),
            SimulationStep(percent: 39, key: "log.verbose.memory", delay: 0.30, verboseOnly: true),
            SimulationStep(percent: 43, key: "log.pac", delay: 0.85),
            SimulationStep(percent: 51, key: "log.ppl", delay: 0.95, failurePoint: true),
            SimulationStep(percent: 58, key: "log.env", delay: 0.95, bootstrap: .working),
            SimulationStep(percent: 66, key: "log.bind", delay: 0.80),
            SimulationStep(percent: 74, key: "log.trustcache", delay: 0.80, bootstrap: .ready),
            SimulationStep(percent: 81, key: "log.iconcache", delay: 0.80),
            SimulationStep(percent: 85, key: "log.verbose.sync", delay: 0.30, verboseOnly: true),
            SimulationStep(percent: 87, key: "log.managers", delay: 0.75, environment: .working),
            SimulationStep(percent: 92, key: "log.reboot", delay: 0.90),
            SimulationStep(percent: 97, key: "log.springboard", delay: 0.90, environment: .ready)
        ]
        if !verbose {
            steps.removeAll(where: { $0.verboseOnly })
        }
        return steps
    }

    private func apply(statusFrom step: SimulationStep) {
        if let value = step.root { rootState = value }
        if let value = step.bootstrap { bootstrapState = value }
        if let value = step.environment { environmentState = value }
    }

    private func pause(_ duration: TimeInterval, speed: Double) async -> Bool {
        guard !Task.isCancelled else { return false }
        let adjusted = max(0.05, duration / max(0.5, speed))
        do {
            try await Task.sleep(nanoseconds: UInt64(adjusted * 1_000_000_000))
            return !Task.isCancelled
        } catch {
            return false
        }
    }

    private func stopRunningSimulation() {
        let wasRunning = simulationState == .running
        let duration = Date().timeIntervalSince(startedAt ?? Date())
        simulationTask?.cancel()
        simulationTask = nil

        if wasRunning {
            recordRun(outcome: .stopped, percent: Int(progress), duration: duration)
        }

        progress = 0
        failureStageKey = nil
        lastFailureMessage = nil
        clearStatuses()
        isJailbroken = false
        jailbrokenAt = nil
        withAnimation(.easeInOut(duration: 0.25)) {
            simulationState = .idle
        }
    }

    private func stopSimulationSilently() {
        simulationTask?.cancel()
        simulationTask = nil
        simulationState = .idle
        logs = []
        progress = 0
        failureStageKey = nil
        lastFailureMessage = nil
        clearStatuses()
        isJailbroken = false
        jailbrokenAt = nil
    }

    private func clearSession() {
        simulationTask?.cancel()
        simulationTask = nil
        simulationState = .idle
        logs = []
        progress = 0
        failureStageKey = nil
        lastFailureMessage = nil
        clearStatuses()
        isJailbroken = false
        jailbrokenAt = nil
        showPackageManagerPicker = false
        startAfterPackageSelection = false
        alert = nil
        sheet = nil
        transientAction = nil
    }

    private func clearStatuses() {
        rootState = .idle
        bootstrapState = .idle
        environmentState = .idle
    }

    // MARK: - History

    private func recordRun(outcome: RunOutcome, percent: Int, duration: TimeInterval) {
        let record = RunRecord(mode: demoMode, outcome: outcome,
                               percent: percent, duration: max(duration, 0))
        runHistory.insert(record, at: 0)
        if runHistory.count > 8 {
            runHistory = Array(runHistory.prefix(8))
        }
    }

    private func persistHistory() {
        guard let data = try? JSONEncoder().encode(runHistory) else { return }
        defaults.set(data, forKey: Keys.history)
    }

    // MARK: - Transient effects and toasts

    private func performTransient(_ action: TransientAction) {
        transientTask?.cancel()
        withAnimation(.easeInOut(duration: 0.25)) {
            transientAction = action
        }
        Haptics.medium()

        transientTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_350_000_000)
            guard let self = self, !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.35)) {
                self.transientAction = nil
            }
            self.showToast(self.t(action.doneKey))
        }
    }

    func showToast(_ message: String) {
        toastTask?.cancel()
        let item = ToastItem(message: message)
        withAnimation(.spring(response: 0.32, dampingFraction: 0.90)) {
            toast = item
        }

        toastTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_300_000_000)
            guard let self = self, !Task.isCancelled else { return }
            guard self.toast?.id == item.id else { return }
            withAnimation(.easeOut(duration: 0.25)) {
                self.toast = nil
            }
        }
    }
}
