import SwiftUI

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var systemScheme

    private var effectiveScheme: ColorScheme {
        switch model.appearance {
        case .system: return systemScheme
        case .dark: return .dark
        case .light: return .light
        }
    }

    private var palette: DopaminePalette {
        DopaminePalette.make(theme: model.theme, scheme: effectiveScheme)
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                BackgroundView(theme: model.theme, palette: palette)

                MainView()
                    .opacity(model.isLaunchPresented ? 0 : 1)
                    .allowsHitTesting(!model.isLaunchPresented && !model.isSimulationVisible)

                if model.isSimulationVisible {
                    SimulationView()
                        .zIndex(2)
                        .transition(.opacity)
                }

                if model.isLaunchPresented {
                    LaunchView()
                        .zIndex(3)
                        .transition(.opacity)
                }

                if let sheet = model.sheet {
                    sheetView(for: sheet)
                        .zIndex(10)
                }

                if model.showPackageManagerPicker {
                    PackageManagerPickerView()
                        .zIndex(12)
                }

                if let alert = model.alert {
                    alertView(for: alert)
                        .zIndex(20)
                }

                if let transient = model.transientAction {
                    transientOverlay(for: transient)
                        .zIndex(30)
                }

                if let toast = model.toast {
                    VStack {
                        Spacer()
                        ToastView(message: toast.message)
                            .padding(.bottom, 26)
                    }
                    .zIndex(40)
                    .allowsHitTesting(false)
                    .transition(.opacity)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .environment(\.dopaminePalette, palette)
            .preferredColorScheme(model.appearance.preferredColorScheme)
            .background(Color.black)
        }
    }

    @ViewBuilder
    private func sheetView(for sheet: AppSheet) -> some View {
        switch sheet {
        case .settings:
            DopamineModal(title: model.t("settings.title"),
                          closeLabel: model.t("settings.a11yClose"),
                          onClose: { model.closeSheet() }) {
                SettingsView()
            }

        case .credits:
            DopamineModal(title: model.t("credits.title"),
                          closeLabel: model.t("common.close"),
                          onClose: { model.closeSheet() }) {
                CreditsView()
            }

        case .license:
            DopamineModal(title: model.t("license.title"),
                          closeLabel: model.t("common.back"),
                          onClose: { model.openSheet(.credits) }) {
                LicenseView()
            }

        case .environment:
            DopamineModal(title: model.t("env.title"),
                          closeLabel: model.t("env.close"),
                          onClose: { model.closeSheet() }) {
                EnvironmentView()
            }
        }
    }

    @ViewBuilder
    private func alertView(for alert: AppAlert) -> some View {
        switch alert {
        case .cancelSimulation:
            DopamineAlertView(title: model.t("sim.cancelTitle"),
                              message: model.t("sim.cancelMessage"),
                              cancelTitle: model.t("sim.keepRunning"),
                              confirmTitle: model.t("sim.cancelConfirm"),
                              destructive: true,
                              onConfirm: { model.confirmAlert() },
                              onCancel: {
                                  Haptics.light()
                                  model.dismissAlert()
                              })

        case .respring:
            DopamineAlertView(title: model.t("alert.respring.title"),
                              message: model.t("alert.respring.message"),
                              cancelTitle: model.t("common.cancel"),
                              confirmTitle: model.t("alert.respring.confirm"),
                              onConfirm: { model.confirmAlert() },
                              onCancel: {
                                  Haptics.light()
                                  model.dismissAlert()
                              })

        case .rebootUserspace:
            DopamineAlertView(title: model.t("alert.reboot.title"),
                              message: model.t("alert.reboot.message"),
                              cancelTitle: model.t("common.cancel"),
                              confirmTitle: model.t("alert.reboot.confirm"),
                              onConfirm: { model.confirmAlert() },
                              onCancel: {
                                  Haptics.light()
                                  model.dismissAlert()
                              })

        case .resetSimulation:
            DopamineAlertView(title: model.t("alert.resetSimulation.title"),
                              message: model.t("settings.resetSimMessage"),
                              cancelTitle: model.t("common.cancel"),
                              confirmTitle: model.t("settings.resetSimulation"),
                              destructive: true,
                              onConfirm: { model.confirmAlert() },
                              onCancel: {
                                  Haptics.light()
                                  model.dismissAlert()
                              })

        case .resetSettings:
            DopamineAlertView(title: model.t("alert.resetSettings.title"),
                              message: model.t("settings.resetSettingsMessage"),
                              cancelTitle: model.t("common.cancel"),
                              confirmTitle: model.t("settings.resetSettings"),
                              destructive: true,
                              onConfirm: { model.confirmAlert() },
                              onCancel: {
                                  Haptics.light()
                                  model.dismissAlert()
                              })
        }
    }

    private func transientOverlay(for action: TransientAction) -> some View {
        ZStack {
            Color.black.opacity(0.90)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                LoadingGlyph(size: 34, tint: .white)
                Text(model.t(action.titleKey))
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text(model.t("transient.note"))
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.white.opacity(0.55))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 40)
        }
        .transition(.opacity)
    }
}
