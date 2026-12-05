import SwiftUI

struct MainView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        GeometryReader { proxy in
            let compact = proxy.size.height < 700
            let rowHeight: CGFloat = compact ? 52 : 73
            let innerPadding: CGFloat = compact ? 10 : 20

            VStack(alignment: .leading, spacing: 0) {
                header

                SimulationStatusStrip(compact: compact)
                    .padding(.top, compact ? 14 : 18)

                Spacer(minLength: compact ? 16 : 24)

                ActionMenuCard(rowHeight: rowHeight, innerPadding: innerPadding)

                Spacer(minLength: compact ? 16 : 24)

                JailbreakButton()
            }
            .padding(.horizontal, 30)
            .padding(.top, min(96, max(24, proxy.size.height * 0.11)))
            .padding(.bottom, max(12, proxy.size.height * 0.02))
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            DopamineLogo(height: 40)

            Text(model.t("main.subtitle.version"))
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(palette.primary)

            Text(model.t("main.subtitle.author"))
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(palette.primary.opacity(0.60))
        }
        .padding(.leading, 5)
        .shadow(color: model.theme.titleShadow ? Color.black.opacity(0.30) : Color.clear,
                radius: 30)
    }
}

private struct SimulationStatusStrip: View {
    let compact: Bool

    @EnvironmentObject private var model: AppModel
    @Environment(\.dopaminePalette) private var palette

    private var accessibilityText: String {
        let parts = SystemComponent.allCases.map { component in
            "\(model.t(component.titleKey)): \(model.statusLabel(for: component))"
        }
        return model.t("status.accessibility") + " " + parts.joined(separator: ", ")
    }

    var body: some View {
        Button {
            Haptics.light()
            model.openSheet(.environment)
        } label: {
            VStack(alignment: .leading, spacing: compact ? 7 : 9) {
                HStack(spacing: 7) {
                    DopamineTag(text: model.t("main.simulatorBadge"), prominent: true)

                    Text("v\(model.appVersion)")
                        .font(.system(size: 9, weight: .regular))
                        .foregroundColor(palette.tertiary)

                    Spacer(minLength: 8)

                    ChevronView()
                        .scaleEffect(0.80, anchor: .trailing)
                }

                HStack(spacing: 0) {
                    ForEach(Array(SystemComponent.allCases.enumerated()), id: \.element) { index, component in
                        statusColumn(for: component)

                        if index < SystemComponent.allCases.count - 1 {
                            Rectangle()
                                .fill(palette.separator)
                                .frame(width: 1, height: 28)
                                .padding(.horizontal, 9)
                        }
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, compact ? 9 : 11)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(palette.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.white.opacity(palette.isLight ? 0.40 : 0.06), lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(DopaminePressStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityHint(model.t("status.accessibilityHint"))
        .accessibilityAddTraits(.isButton)
    }

    private func statusColumn(for component: SystemComponent) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) {
                DopamineStatusDot(state: model.state(for: component))
                Text(model.t(component.titleKey))
                    .font(.system(size: 8, weight: .semibold))
                    .tracking(0.55)
                    .foregroundColor(palette.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
            }

            Text(model.statusLabel(for: component))
                .font(.system(size: 10.5, weight: .medium))
                .foregroundColor(palette.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.70)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct ActionMenuCard: View {
    let rowHeight: CGFloat
    let innerPadding: CGFloat

    @EnvironmentObject private var model: AppModel
    @Environment(\.dopaminePalette) private var palette

    private var actions: [ActionDescriptor] {
        [
            ActionDescriptor(id: "settings",
                             title: model.t("actions.settings"),
                             icon: "gearshape",
                             showsChevron: true,
                             action: { model.openSheet(.settings) }),
            ActionDescriptor(id: "respring",
                             title: model.t("actions.respring"),
                             icon: "arrow.clockwise",
                             showsChevron: false,
                             action: { model.requestRespring() }),
            ActionDescriptor(id: "reboot",
                             title: model.t("actions.reboot"),
                             icon: "arrow.clockwise.circle",
                             showsChevron: false,
                             action: { model.requestRebootUserspace() }),
            ActionDescriptor(id: "credits",
                             title: model.t("actions.credits"),
                             icon: "info.circle",
                             showsChevron: true,
                             action: { model.openSheet(.credits) })
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(actions.enumerated()), id: \.element.id) { index, action in
                ActionMenuRow(action: action, rowHeight: rowHeight)

                if index < actions.count - 1 {
                    Rectangle()
                        .fill(palette.separator)
                        .frame(height: 1)
                        .padding(.horizontal, 10)
                }
            }
        }
        .padding(.horizontal, innerPadding)
        .padding(.vertical, 5)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(palette.card)
        )
    }
}

private struct ActionDescriptor {
    let id: String
    let title: String
    let icon: String
    let showsChevron: Bool
    let action: () -> Void
}

private struct ActionMenuRow: View {
    let action: ActionDescriptor
    let rowHeight: CGFloat

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        Button {
            Haptics.light()
            action.action()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: action.icon)
                    .font(.system(size: 14, weight: .medium))
                    .frame(width: 22)
                    .foregroundColor(palette.primary)

                Text(action.title)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(palette.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.76)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if action.showsChevron {
                    ChevronView()
                        .padding(.trailing, 4)
                }
            }
            .padding(.horizontal, 0)
            .frame(height: rowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(DopaminePressStyle())
        .accessibilityLabel(action.title)
    }
}

private struct JailbreakButton: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dopaminePalette) private var palette

    private var iconName: String {
        if model.isJailbroken { return "lock.open" }
        if model.hasFailure { return "arrow.clockwise" }
        return "lock.open"
    }

    private var actionHint: String {
        if model.isJailbroken { return model.t("status.accessibilityHint") }
        return model.t("main.button.jailbreak")
    }

    var body: some View {
        Button {
            if model.isJailbroken {
                Haptics.light()
                model.openSheet(.environment)
            } else {
                model.requestSimulationStart()
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: iconName)
                    .font(.system(size: 14, weight: .medium))
                Text(model.primaryButtonTitle)
                    .font(.system(size: 17, weight: .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundColor(palette.primary)
            .opacity(model.isJailbroken ? 0.68 : 1.0)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(palette.card)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(DopaminePressStyle())
        .accessibilityLabel(model.primaryButtonTitle)
        .accessibilityHint(actionHint)
    }
}
