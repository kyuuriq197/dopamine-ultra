import SwiftUI
import UIKit

struct SimulationView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dopaminePalette) private var palette

    @State private var appeared = false

    private let bottomAnchorID = "simulation-log-bottom"

    private var isRunning: Bool {
        model.simulationState == .running
    }

    private var title: String {
        switch model.simulationState {
        case .running: return model.t("sim.title.running")
        case .failed: return model.t("sim.title.failed")
        case .succeeded: return model.t("sim.title.done")
        case .idle: return model.t("sim.title.running")
        }
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                dimBackground

                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: max(72, proxy.size.height * 0.10))

                    panel
                        .frame(maxHeight: .infinity)
                        .offset(y: appeared ? 0 : 70)
                        .opacity(appeared ? 1 : 0.65)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.spring(response: 0.58, dampingFraction: 0.92)) {
                appeared = true
            }
        }
    }

    private var dimBackground: some View {
        ZStack {
            Color.black.opacity(palette.isLight ? 0.20 : 0.44)
            LinearGradient(
                colors: [
                    Color.black.opacity(palette.isLight ? 0.05 : 0.08),
                    Color.black.opacity(palette.isLight ? 0.10 : 0.24)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }

    private var panel: some View {
        VStack(spacing: 0) {
            panelHeader
            DopamineProgressBar(value: model.progress / 100.0)
                .padding(.horizontal, 22)
                .padding(.top, 14)

            logArea

            if model.simulationState == .failed {
                failureFooter
            } else if model.simulationState == .succeeded {
                successFooter
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(panelBackground)
        .clipShape(TopRoundedRectangle(radius: 28))
        .overlay(
            TopRoundedRectangle(radius: 28)
                .strokeBorder(Color.white.opacity(palette.isLight ? 0.42 : 0.08),
                              lineWidth: 1)
        )
    }

    private var panelBackground: some View {
        ZStack {
            TopRoundedRectangle(radius: 28)
                .fill(.ultraThinMaterial)
            TopRoundedRectangle(radius: 28)
                .fill(palette.isLight ? Color.white.opacity(0.70) : Color.black.opacity(0.24))
            TopRoundedRectangle(radius: 28)
                .fill(palette.panel)
        }
    }

    private var panelHeader: some View {
        VStack(spacing: 0) {
            HStack(spacing: 9) {
                Button {
                    if isRunning {
                        Haptics.light()
                        model.requestSimulationCancel()
                    } else {
                        Haptics.light()
                        model.dismissSimulation()
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(palette.secondary)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(palette.field))
                        .contentShape(Circle())
                }
                .buttonStyle(DopaminePressStyle())
                .accessibilityLabel(isRunning ? model.t("sim.cancelA11y") : model.t("sim.close"))

                DopamineTag(text: model.t("sim.simulated"))

                Spacer(minLength: 8)

                if model.showPercent {
                    Text(model.tf("sim.percent", Int(model.progress)))
                        .font(.system(size: 13, weight: .medium))
                        .monospacedDigit()
                        .foregroundColor(palette.secondary)
                        .animation(.easeOut(duration: 0.25), value: model.progress)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)

            HStack(spacing: 10) {
                if isRunning {
                    DoubleHelixIndicator()
                }

                Text(title)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(palette.primary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, isRunning ? 4 : 8)
        }
    }

    private var logArea: some View {
        GeometryReader { logProxy in
            ScrollViewReader { reader in
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) {
                        ForEach(model.logs) { entry in
                            SimulationLogRow(entry: entry)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }

                        Color.clear
                            .frame(height: 1)
                            .id(bottomAnchorID)
                    }
                    .frame(maxWidth: .infinity,
                           minHeight: logProxy.size.height,
                           alignment: .bottom)
                    .padding(.horizontal, 25)
                    .padding(.top, 12)
                    .padding(.bottom, 28)
                }
                .onAppear {
                    reader.scrollTo(bottomAnchorID, anchor: .bottom)
                }
                .onChange(of: model.logs.count) { _ in
                    withAnimation(.easeOut(duration: 0.25)) {
                        reader.scrollTo(bottomAnchorID, anchor: .bottom)
                    }
                }
                .onChange(of: model.simulationState) { _ in
                    withAnimation(.easeOut(duration: 0.25)) {
                        reader.scrollTo(bottomAnchorID, anchor: .bottom)
                    }
                }
            }
        }
    }

    private var successFooter: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                ForEach(SystemComponent.allCases, id: \.self) { component in
                    HStack(spacing: 4) {
                        DopamineStatusDot(state: combinedState(for: component))
                        Text(model.t(component.titleKey))
                            .font(.system(size: 8, weight: .semibold))
                            .tracking(0.4)
                            .foregroundColor(palette.secondary)
                    }
                    if component != SystemComponent.allCases.last {
                        Spacer(minLength: 4)
                    }
                }
            }

            Text(model.t("sim.successMessage"))
                .font(.system(size: 11.5, weight: .regular))
                .foregroundColor(palette.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            DopaminePrimaryButton(title: model.t("sim.continue"),
                                  systemImage: "checkmark",
                                  action: { model.dismissSimulation() })
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 26)
    }

    private var failureFooter: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 8) {
                Text(model.t("sim.demoError"))
                    .font(.system(size: 9, weight: .heavy))
                    .tracking(1.1)
                    .foregroundColor(palette.danger)

                Spacer(minLength: 8)

                Button {
                    copyLog()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 10, weight: .medium))
                        Text(model.t("sim.copyLog"))
                            .font(.system(size: 10.5, weight: .medium))
                    }
                    .foregroundColor(palette.secondary)
                    .contentShape(Rectangle())
                }
                .buttonStyle(DopaminePressStyle())
                .accessibilityLabel(model.t("sim.copyLog"))
            }

            Text(model.lastFailureMessage ?? "")
                .font(.system(size: 12.5, weight: .regular))
                .foregroundColor(palette.secondary)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 10) {
                Button {
                    Haptics.light()
                    model.dismissSimulation()
                } label: {
                    Text(model.t("sim.close"))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(palette.primary)
                        .frame(width: 104)
                        .frame(height: 48)
                        .overlay(
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .strokeBorder(palette.primary.opacity(0.20), lineWidth: 1)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(DopaminePressStyle())

                DopaminePrimaryButton(title: model.t("sim.retry"),
                                      systemImage: "arrow.clockwise",
                                      action: { model.retrySimulation() })
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(palette.field)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(palette.danger.opacity(0.20), lineWidth: 1)
        )
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 26)
    }

    private func combinedState(for component: SystemComponent) -> ComponentState {
        let state = model.state(for: component)
        return state == .ready ? .ready : state
    }

    private func copyLog() {
        let header = "\(model.t("app.title")) \(model.appVersion) — \(title)"
        let body = model.logs.map { $0.text }.joined(separator: "\n")
        UIPasteboard.general.string = header + "\n\n" + body
        Haptics.light()
        model.showToast(model.t("sim.copied"))
    }
}

private struct SimulationLogRow: View {
    let entry: LogEntry

    @Environment(\.dopaminePalette) private var palette

    private var opacity: Double {
        switch entry.state {
        case .running: return 0.92
        case .completed: return 0.50
        case .success: return 0.55
        case .failed: return 1.0
        }
    }

    var body: some View {
        HStack(spacing: 15) {
            indicator
                .frame(width: 30, height: 30)

            Text(entry.text)
                .font(.system(size: entry.state == .running ? 20 : 18, weight: .regular))
                .foregroundColor(entry.state == .failed ? palette.danger : palette.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.68)

            Spacer(minLength: 0)
        }
        .frame(height: 40)
        .opacity(opacity)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var indicator: some View {
        switch entry.state {
        case .running:
            LoadingGlyph(size: 27)
        case .completed:
            Image(systemName: "checkmark")
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(palette.primary)
        case .success:
            Image(systemName: "lock.open")
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(palette.primary)
        case .failed:
            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(palette.danger)
        }
    }
}
