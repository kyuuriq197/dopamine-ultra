import SwiftUI

struct EnvironmentView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dopaminePalette) private var palette

    private var overallState: ComponentState {
        if model.isJailbroken { return .ready }
        if model.hasFailure || model.simulationState == .failed { return .failed }
        return .idle
    }

    private var summaryText: String {
        switch overallState {
        case .ready: return model.t("env.active")
        case .failed: return model.t("env.failed")
        default: return model.t("env.idle")
        }
    }

    private var summaryColor: Color {
        switch overallState {
        case .ready: return palette.success
        case .failed: return palette.danger
        default: return palette.tertiary
        }
    }

    private var summaryIcon: String {
        switch overallState {
        case .ready: return "checkmark.shield.fill"
        case .failed: return "exclamationmark.triangle.fill"
        default: return "circle.dashed"
        }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                summary
                statusList
                actionSection
                configurationSection
                historySection
                footer
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 26)
        }
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 12) {
            DopamineTag(text: model.t("env.subtitle"))

            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(summaryColor.opacity(0.13))
                        .frame(width: 42, height: 42)
                    Image(systemName: summaryIcon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(summaryColor)
                }

                Text(summaryText)
                    .font(.system(size: 13.5, weight: .regular))
                    .foregroundColor(palette.primary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var statusList: some View {
        VStack(spacing: 0) {
            ForEach(Array(SystemComponent.allCases.enumerated()), id: \.element) { index, component in
                statusRow(component)

                if index < SystemComponent.allCases.count - 1 {
                    Rectangle()
                        .fill(palette.separator)
                        .frame(height: 1)
                        .padding(.leading, 46)
                }
            }
        }
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(palette.field)
        )
    }

    private func statusRow(_ component: SystemComponent) -> some View {
        let state = model.state(for: component)
        let color = stateColor(state)

        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: iconName(for: component))
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(color)
                .frame(width: 22, height: 26)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(model.t(component.titleKey))
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(0.7)
                        .foregroundColor(palette.secondary)
                    DopamineStatusDot(state: state)
                }

                Text(model.statusLabel(for: component))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(palette.primary)

                Text(model.t("env.\(component.rawValue).note"))
                    .font(.system(size: 10.5, weight: .regular))
                    .foregroundColor(palette.tertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 4)
        }
        .padding(.vertical, 11)
    }

    @ViewBuilder
    private var actionSection: some View {
        if !model.isJailbroken && model.simulationState != .running {
            DopaminePrimaryButton(title: model.hasFailure ? model.t("env.retry") : model.t("env.run"),
                                  systemImage: model.hasFailure ? "arrow.clockwise" : "play.fill",
                                  action: { model.runSimulationFromEnvironment() })
        }
    }

    private var configurationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            DopamineSectionHeader(title: model.t("settings.section.jailbreak"))

            VStack(spacing: 0) {
                infoRow(title: model.t("settings.demoMode"),
                        value: model.t(model.demoMode.titleKey),
                        icon: "slider.horizontal.3")
                rowSeparator
                infoRow(title: model.t("env.packageManagers"),
                        value: model.selectedManagerSummary,
                        icon: "shippingbox")
                rowSeparator
                infoRow(title: model.t("settings.jetsam"),
                        value: "\(Int(model.jetsamMultiplier))×",
                        icon: "memorychip")
                rowSeparator
                infoRow(title: model.t("settings.tweaks"),
                        value: model.t(model.tweakInjection ? "common.on" : "common.off"),
                        icon: "wrench.and.screwdriver")
                rowSeparator
                infoRow(title: model.t("settings.jit"),
                        value: model.t(model.appJITEnabled ? "common.on" : "common.off"),
                        icon: "bolt")
            }
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(palette.field)
            )
        }
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            DopamineSectionHeader(title: model.t("env.recentRuns"))

            if model.runHistory.isEmpty {
                Text(model.t("env.noRuns"))
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(palette.tertiary)
                    .padding(.horizontal, 4)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(model.runHistory.prefix(8).enumerated()), id: \.element.id) { index, record in
                        historyRow(record)

                        if index < min(model.runHistory.count, 8) - 1 {
                            Rectangle()
                                .fill(palette.separator)
                                .frame(height: 1)
                                .padding(.leading, 30)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(palette.field)
                )
            }
        }
    }

    private func historyRow(_ record: RunRecord) -> some View {
        let color = outcomeColor(record.outcome)

        return HStack(spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(model.t(record.mode.titleKey))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(palette.primary)
                    Text("\(record.percent)%")
                        .font(.system(size: 10, weight: .regular))
                        .monospacedDigit()
                        .foregroundColor(palette.tertiary)
                }

                Text(detailText(for: record))
                    .font(.system(size: 9.5, weight: .regular))
                    .foregroundColor(palette.tertiary)
            }

            Spacer(minLength: 4)

            Text(outcomeLabel(record.outcome))
                .font(.system(size: 9.5, weight: .semibold))
                .foregroundColor(color)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(Capsule().fill(color.opacity(0.11)))
        }
        .padding(.vertical, 10)
    }

    private func infoRow(title: String, value: String, icon: String) -> some View {
        DopamineInfoRow(title: title, value: value, systemImage: icon)
    }

    private var rowSeparator: some View {
        Rectangle()
            .fill(palette.separator)
            .frame(height: 1)
            .padding(.leading, 34)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(model.t("env.disclaimer"))
                .font(.system(size: 10.5, weight: .regular))
                .foregroundColor(palette.tertiary)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func stateColor(_ state: ComponentState) -> Color {
        switch state {
        case .idle: return palette.tertiary
        case .working: return palette.warning
        case .ready: return palette.success
        case .failed: return palette.danger
        }
    }

    private func iconName(for component: SystemComponent) -> String {
        switch component {
        case .root: return "internaldrive"
        case .bootstrap: return "shippingbox"
        case .environment: return "lock.open"
        }
    }

    private func outcomeLabel(_ outcome: RunOutcome) -> String {
        switch outcome {
        case .success: return model.t("env.success")
        case .failure: return model.t("env.failure")
        case .stopped: return model.t("env.stopped")
        }
    }

    private func outcomeColor(_ outcome: RunOutcome) -> Color {
        switch outcome {
        case .success: return palette.success
        case .failure: return palette.danger
        case .stopped: return palette.tertiary
        }
    }

    private func detailText(for record: RunRecord) -> String {
        let locale = Locale(identifier: model.resolvedLanguageCode == "ru" ? "ru_RU" : "en_US")
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        let date = formatter.string(from: record.date)
        let duration = String(format: "%.1f s", locale: locale, record.duration)
        return "\(date) · \(duration)"
    }
}
