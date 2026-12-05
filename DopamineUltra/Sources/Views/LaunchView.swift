import SwiftUI

struct LaunchView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dopaminePalette) private var palette

    @State private var selectedMode: DemoMode = .full

    var body: some View {
        GeometryReader { proxy in
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    topBar

                    Spacer()
                        .frame(height: max(28, proxy.size.height * 0.075))

                    DopamineTag(text: model.t("launch.kicker"), prominent: true)
                        .padding(.bottom, 14)

                    Text(model.t("launch.heading"))
                        .font(.system(size: 29, weight: .semibold))
                        .tracking(-0.4)
                        .foregroundColor(palette.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(model.t("launch.hint"))
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(palette.secondary)
                        .padding(.top, 7)
                        .fixedSize(horizontal: false, vertical: true)

                    modeList
                        .padding(.top, 22)

                    Spacer()
                        .frame(height: 22)

                    openButton

                    HStack(alignment: .center, spacing: 10) {
                        Text(model.tf("launch.version", model.appVersion, model.appBuild))
                            .font(.system(size: 10, weight: .regular))
                            .foregroundColor(palette.tertiary)
                        Spacer(minLength: 4)
                        DopamineTag(text: model.t("main.simulatorBadge"))
                    }
                    .padding(.top, 13)

                    Text(model.t("launch.disclaimer"))
                        .font(.system(size: 10.5, weight: .regular))
                        .foregroundColor(palette.tertiary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 9)
                }
                .padding(.horizontal, 30)
                .padding(.top, max(14, proxy.size.height * 0.025))
                .padding(.bottom, 28)
                .frame(minHeight: proxy.size.height, alignment: .top)
            }
        }
        .onAppear {
            selectedMode = model.demoMode
        }
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            DopamineLogo(height: 30)

            Spacer(minLength: 6)

            Button {
                model.cycleLanguage()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "globe")
                        .font(.system(size: 10, weight: .medium))
                    Text(model.language.shortTitle)
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(0.4)
                }
                .foregroundColor(palette.primary)
                .padding(.horizontal, 9)
                .frame(height: 30)
                .background(
                    Capsule(style: .continuous)
                        .fill(palette.primary.opacity(0.09))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(palette.primary.opacity(0.18), lineWidth: 1)
                )
                .contentShape(Capsule())
            }
            .buttonStyle(DopaminePressStyle())
            .accessibilityLabel(model.t("lang.title"))
            .accessibilityValue(model.t(model.language.titleKey))

            Button {
                Haptics.light()
                model.dismissLaunch()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(palette.secondary)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(palette.primary.opacity(0.08)))
                    .contentShape(Circle())
            }
            .buttonStyle(DopaminePressStyle())
            .accessibilityLabel(model.t("launch.dismiss"))
        }
    }

    private var modeList: some View {
        VStack(spacing: 10) {
            ForEach(DemoMode.allCases) { mode in
                modeRow(mode)
            }
        }
    }

    private func modeRow(_ mode: DemoMode) -> some View {
        let isSelected = selectedMode == mode

        return Button {
            Haptics.light()
            withAnimation(.easeOut(duration: 0.18)) {
                selectedMode = mode
            }
        } label: {
            HStack(spacing: 13) {
                Image(systemName: iconName(for: mode))
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(iconColor(for: mode))
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(palette.primary.opacity(0.10)))

                VStack(alignment: .leading, spacing: 3) {
                    Text(model.t(mode.titleKey))
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(palette.primary)
                    Text(model.t(mode.subtitleKey))
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(palette.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 19, weight: .regular))
                    .foregroundColor(isSelected ? palette.primary : palette.tertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(palette.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isSelected ? palette.primary.opacity(0.32) : Color.white.opacity(0.06),
                                  lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(DopaminePressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var openButton: some View {
        Button {
            Haptics.medium()
            model.beginSession(mode: selectedMode)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "arrow.right")
                    .font(.system(size: 14, weight: .medium))
                Text(model.t("launch.open"))
                    .font(.system(size: 17, weight: .regular))
            }
            .foregroundColor(palette.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(palette.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(palette.primary.opacity(0.14), lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(DopaminePressStyle())
    }

    private func iconName(for mode: DemoMode) -> String {
        switch mode {
        case .full: return "bolt.fill"
        case .quick: return "hare.fill"
        case .failure: return "exclamationmark.triangle.fill"
        }
    }

    private func iconColor(for mode: DemoMode) -> Color {
        switch mode {
        case .full: return palette.primary
        case .quick: return palette.primary
        case .failure: return palette.danger
        }
    }
}
