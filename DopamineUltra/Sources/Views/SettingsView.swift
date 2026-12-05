import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dopaminePalette) private var palette

    private var speedText: String {
        let locale = Locale(identifier: model.resolvedLanguageCode == "ru" ? "ru_RU" : "en_US")
        return String(format: "%.1f×", locale: locale, model.speed)
    }

    private var appearanceOptions: [SegmentOption] {
        AppearanceMode.allCases.map { mode in
            SegmentOption(id: mode.rawValue, title: model.t(mode.titleKey))
        }
    }

    private var languageOptions: [SegmentOption] {
        AppLanguage.allCases.map { language in
            let key: String
            switch language {
            case .system: key = "lang.system"
            case .russian: key = "lang.ru"
            case .english: key = "lang.en"
            }
            return SegmentOption(id: language.rawValue, title: model.t(key))
        }
    }

    private var jetsamOptions: [SegmentOption] {
        (1...4).map { SegmentOption(id: String($0), title: "\($0)×") }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                demoSection
                simulationSection
                appearanceSection
                dataSection
                footer
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 26)
        }
    }

    private var demoSection: some View {
        section(model.t("settings.section.demo")) {
            VStack(spacing: 4) {
                ForEach(DemoMode.allCases) { mode in
                    DopamineChoiceRow(title: model.t(mode.titleKey),
                                      subtitle: model.t(mode.subtitleKey),
                                      systemImage: iconName(for: mode),
                                      isSelected: model.demoMode == mode,
                                      action: {
                                          withAnimation(.easeOut(duration: 0.18)) {
                                              model.applyDemoMode(mode)
                                          }
                                      })
                }
            }

            VStack(spacing: 7) {
                HStack(spacing: 8) {
                    Text(model.t("settings.speed"))
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(palette.primary)
                    Spacer(minLength: 8)
                    Text(speedText)
                        .font(.system(size: 12, weight: .medium))
                        .monospacedDigit()
                        .foregroundColor(palette.secondary)
                }

                Slider(value: $model.speed, in: 0.5...2.0, step: 0.1)
                    .tint(palette.accent)
                    .accessibilityLabel(model.t("settings.speed"))

                HStack {
                    Text("0.5×")
                    Spacer()
                    Text("2.0×")
                }
                .font(.system(size: 9, weight: .regular))
                .foregroundColor(palette.tertiary)
            }
            .padding(.top, 4)

            VStack(spacing: 2) {
                DopamineToggleRow(title: model.t("settings.showPercent"),
                                  isOn: $model.showPercent)
                DopamineToggleRow(title: model.t("settings.verbose"),
                                  isOn: $model.verboseLogs)
            }
        }
    }

    private var simulationSection: some View {
        section(model.t("settings.section.jailbreak")) {
            VStack(spacing: 2) {
                DopamineToggleRow(title: model.t("settings.tweaks"),
                                  isOn: $model.tweakInjection)
                DopamineToggleRow(title: model.t("settings.jit"),
                                  isOn: $model.appJITEnabled)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(model.t("settings.jetsam"))
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(palette.primary)
                    Spacer(minLength: 8)
                    Text("\(Int(model.jetsamMultiplier))×")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(palette.secondary)
                }

                DopamineSegmentedControl(
                    options: jetsamOptions,
                    selection: Binding(
                        get: { String(Int(model.jetsamMultiplier)) },
                        set: { value in
                            if let amount = Int(value) {
                                model.jetsamMultiplier = Double(amount)
                            }
                        }
                    )
                )
            }

            VStack(alignment: .leading, spacing: 9) {
                Text(model.t("settings.managers"))
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(palette.primary)

                VStack(spacing: 10) {
                    ForEach(PackageManagerOption.all) { manager in
                        managerRow(manager)
                    }
                }

                Text(model.t("settings.managersNote"))
                    .font(.system(size: 10.5, weight: .regular))
                    .foregroundColor(model.selectedManagers.isEmpty ? palette.danger : palette.tertiary)
                    .lineSpacing(1.5)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var appearanceSection: some View {
        section(model.t("settings.section.appearance")) {
            VStack(alignment: .leading, spacing: 9) {
                Text(model.t("settings.theme"))
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(palette.primary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(DopamineTheme.all) { theme in
                            themeSwatch(theme)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            VStack(alignment: .leading, spacing: 7) {
                Text(model.t("settings.appearance"))
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(palette.primary)

                DopamineSegmentedControl(
                    options: appearanceOptions,
                    selection: Binding(
                        get: { model.appearance.rawValue },
                        set: { value in
                            if let mode = AppearanceMode(rawValue: value) {
                                model.appearance = mode
                            }
                        }
                    )
                )
            }

            VStack(alignment: .leading, spacing: 7) {
                Text(model.t("settings.language"))
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(palette.primary)

                DopamineSegmentedControl(
                    options: languageOptions,
                    selection: Binding(
                        get: { model.language.rawValue },
                        set: { value in
                            if let language = AppLanguage(rawValue: value) {
                                model.language = language
                            }
                        }
                    )
                )
            }
        }
    }

    private var dataSection: some View {
        section(model.t("settings.section.data")) {
            VStack(spacing: 10) {
                DopamineOutlineButton(title: model.t("settings.resetSimulation"),
                                      systemImage: "arrow.counterclockwise",
                                      action: { model.requestSimulationReset() })

                DopamineOutlineButton(title: model.t("settings.resetSettings"),
                                      systemImage: "trash",
                                      destructive: true,
                                      action: { model.requestSettingsReset() })
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 8) {
            Text(model.t("settings.disclaimer"))
                .font(.system(size: 10.5, weight: .regular))
                .foregroundColor(palette.tertiary)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(model.tf("settings.versionFooter", model.appVersion, model.appBuild))
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(palette.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 2)
    }

    private func managerRow(_ manager: PackageManagerOption) -> some View {
        HStack(spacing: 10) {
            Image(manager.assetName)
                .resizable()
                .scaledToFill()
                .frame(width: 26, height: 26)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            Text(manager.name)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(palette.primary)

            Spacer(minLength: 4)

            Toggle("", isOn: Binding(
                get: { model.selectedManagers.contains(manager.id) },
                set: { isOn in
                    if isOn != model.selectedManagers.contains(manager.id) {
                        model.toggleManager(manager.id)
                    }
                }
            ))
            .labelsHidden()
            .tint(palette.accent)
            .accessibilityLabel(manager.name)
        }
    }

    private func themeSwatch(_ theme: DopamineTheme) -> some View {
        let isSelected = model.themeKey == theme.key

        return Button {
            guard !isSelected else { return }
            Haptics.light()
            withAnimation(.easeInOut(duration: 0.25)) {
                model.themeKey = theme.key
            }
        } label: {
            VStack(spacing: 6) {
                ZStack(alignment: .topTrailing) {
                    Image(theme.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 72, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.45), radius: 3, y: 1)
                            .padding(5)
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(isSelected ? palette.primary : Color.white.opacity(0.14),
                                      lineWidth: isSelected ? 2 : 1)
                )

                Text(theme.name)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? palette.primary : palette.secondary)
                    .lineLimit(1)
                    .frame(width: 78)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(DopaminePressStyle())
        .accessibilityLabel(theme.name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func section<Content: View>(_ title: String,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            DopamineSectionHeader(title: title)
            content()
        }
    }

    private func iconName(for mode: DemoMode) -> String {
        switch mode {
        case .full: return "bolt.fill"
        case .quick: return "hare.fill"
        case .failure: return "exclamationmark.triangle.fill"
        }
    }
}
