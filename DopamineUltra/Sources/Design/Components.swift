import SwiftUI

struct DopaminePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .opacity(configuration.isPressed ? 0.72 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// The translucent surface used by the original Dopamine modal panels.
struct DopaminePanelSurface: View {
    @Environment(\.dopaminePalette) private var palette
    var cornerRadius: CGFloat = 16

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(.ultraThinMaterial)
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(palette.isLight ? Color.white.opacity(0.68) : Color.black.opacity(0.18))
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(palette.panel)
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(palette.isLight ? 0.55 : 0.10), lineWidth: 1)
        }
    }
}

struct DopamineLogo: View {
    var height: CGFloat = 40
    var showsUltraBadge: Bool = true

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Image("Dopamine")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: height * 5.075, height: height)
                .foregroundColor(palette.primary)
                .accessibilityLabel("Dopamine")

            if showsUltraBadge {
                Text("ULTRA")
                    .font(.system(size: 9, weight: .heavy))
                    .tracking(1.3)
                    .foregroundColor(palette.primary.opacity(0.82))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background(
                        Capsule(style: .continuous)
                            .fill(palette.primary.opacity(0.08))
                    )
                    .overlay(
                        Capsule(style: .continuous)
                            .strokeBorder(palette.primary.opacity(0.28), lineWidth: 1)
                    )
                    .offset(y: 2)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Dopamine Ultra")
    }
}

struct DopamineModalHeader: View {
    let title: String
    let closeLabel: String
    let onClose: () -> Void

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Text(title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(palette.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.horizontal, 44)

                HStack {
                    Spacer()
                    Button {
                        Haptics.light()
                        onClose()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(palette.secondary)
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(palette.field))
                            .contentShape(Circle())
                    }
                    .buttonStyle(DopaminePressStyle())
                    .accessibilityLabel(closeLabel)
                }
            }
            .padding(.horizontal, 18)

            Rectangle()
                .fill(palette.separator)
                .frame(height: 1)
                .padding(.horizontal, 20)
        }
        .padding(.top, 16)
    }
}

struct DopamineSectionHeader: View {
    let title: String
    var trailing: String? = nil

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.0)
                .foregroundColor(palette.tertiary)
            Spacer(minLength: 8)
            if let trailing {
                Text(trailing)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(palette.tertiary)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 4)
    }
}

struct ChevronView: View {
    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 15, weight: .regular))
            .foregroundColor(palette.secondary)
    }
}

struct LoadingGlyph: View {
    var size: CGFloat = 28
    var tint: Color? = nil

    @Environment(\.dopaminePalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var spinning = false

    var body: some View {
        Image("Loading")
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .foregroundColor(tint ?? palette.primary)
            .frame(width: size, height: size)
            .rotationEffect(.degrees(spinning ? 360 : 0))
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: 1.1).repeatForever(autoreverses: false)) {
                    spinning = true
                }
            }
    }
}

/// A small recreation of Dopamine's double helix loader.
struct DoubleHelixIndicator: View {
    @Environment(\.dopaminePalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { timeline in
            Canvas { context, size in
                let time = reduceMotion ? 0.0 : timeline.date.timeIntervalSinceReferenceDate
                let count = 10
                let step = size.width / CGFloat(count)

                for index in 0..<count {
                    let x = step * (CGFloat(index) + 0.5)
                    let phase = time * 3.1 + Double(index) * 0.58

                    for strand in 0..<2 {
                        let strandPhase = phase + (strand == 0 ? 0 : Double.pi)
                        let y = size.height / 2 + CGFloat(sin(strandPhase)) * (size.height * 0.34)
                        let diameter = 2.0 + CGFloat((sin(strandPhase) + 1) / 2) * 1.2
                        let alpha = 0.45 + (sin(strandPhase) + 1) / 2 * 0.5
                        let rect = CGRect(x: x - diameter / 2, y: y - diameter / 2,
                                          width: diameter, height: diameter)
                        context.fill(Path(ellipseIn: rect),
                                     with: .color(palette.primary.opacity(alpha)))
                    }
                }
            }
        }
        .frame(width: 30, height: 12)
        .accessibilityHidden(true)
    }
}

struct PickerOption: Identifiable {
    let id: String
    let title: String
    var subtitle: String? = nil
    var assetName: String? = nil
    var color: Color? = nil
    var badge: String? = nil
}

struct OptionPickerView: View {
    let title: String
    let options: [PickerOption]
    let selectedID: String
    let closeLabel: String
    let onSelect: (String) -> Void
    let onClose: () -> Void

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        ZStack {
            Color.black.opacity(0.32)
                .ignoresSafeArea()
                .onTapGesture(perform: onClose)

            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(palette.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    Spacer()

                    Button {
                        Haptics.light()
                        onClose()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(palette.secondary)
                            .frame(width: 28, height: 28)
                            .background(Circle().fill(palette.field))
                            .contentShape(Circle())
                    }
                    .buttonStyle(DopaminePressStyle())
                    .accessibilityLabel(closeLabel)
                }
                .padding(.horizontal, 16)
                .padding(.top, 15)
                .padding(.bottom, 12)

                Rectangle()
                    .fill(palette.separator)
                    .frame(height: 1)
                    .padding(.horizontal, 16)

                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(Array(options.enumerated()), id: \.element.id) { index, option in
                            Button {
                                Haptics.light()
                                onSelect(option.id)
                            } label: {
                                HStack(spacing: 12) {
                                    leadingView(for: option)

                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack(spacing: 7) {
                                            Text(option.title)
                                                .font(.system(size: 15, weight: .medium))
                                                .foregroundColor(palette.primary)
                                                .lineLimit(1)
                                            if let badge = option.badge {
                                                Text(badge)
                                                    .font(.system(size: 9, weight: .semibold))
                                                    .foregroundColor(palette.accent)
                                                    .padding(.horizontal, 5)
                                                    .padding(.vertical, 2)
                                                    .background(Capsule().fill(palette.accent.opacity(0.12)))
                                            }
                                        }
                                        if let subtitle = option.subtitle {
                                            Text(subtitle)
                                                .font(.system(size: 12, weight: .regular))
                                                .foregroundColor(palette.secondary)
                                                .lineLimit(2)
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                    }

                                    Spacer(minLength: 8)

                                    Image(systemName: option.id == selectedID ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 19, weight: .regular))
                                        .foregroundColor(option.id == selectedID ? palette.primary : palette.tertiary)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 11)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(DopaminePressStyle())

                            if index < options.count - 1 {
                                Rectangle()
                                    .fill(palette.separator)
                                    .frame(height: 1)
                                    .padding(.leading, 44)
                                    .padding(.trailing, 16)
                            }
                        }
                    }
                }
                .frame(maxHeight: 340)
            }
            .background(DopaminePanelSurface(cornerRadius: 16))
            .frame(maxWidth: 330)
            .padding(.horizontal, 24)
            .shadow(color: Color.black.opacity(palette.isLight ? 0.18 : 0.35), radius: 24, y: 10)
            .transition(.scale(scale: 0.94).combined(with: .opacity))
        }
    }

    @ViewBuilder
    private func leadingView(for option: PickerOption) -> some View {
        if let assetName = option.assetName {
            Image(assetName)
                .resizable()
                .scaledToFill()
                .frame(width: 28, height: 28)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        } else if let color = option.color {
            Circle()
                .fill(color)
                .frame(width: 18, height: 18)
                .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1))
                .frame(width: 28)
        } else {
            Color.clear.frame(width: 0, height: 0)
        }
    }
}

struct DopamineAlertView: View {
    let title: String
    let message: String
    let cancelTitle: String
    let confirmTitle: String
    var destructive: Bool = false
    let onConfirm: () -> Void
    let onCancel: () -> Void

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        ZStack {
            palette.scrim
                .ignoresSafeArea()
                .onTapGesture(perform: onCancel)

            VStack(spacing: 0) {
                VStack(spacing: 8) {
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(palette.primary)
                        .multilineTextAlignment(.center)
                    Text(message)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(palette.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 18)

                Rectangle()
                    .fill(palette.separator)
                    .frame(height: 1)

                HStack(spacing: 0) {
                    Button(action: onCancel) {
                        Text(cancelTitle)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(palette.secondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(DopaminePressStyle())

                    Rectangle()
                        .fill(palette.separator)
                        .frame(width: 1, height: 48)

                    Button(action: onConfirm) {
                        Text(confirmTitle)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(destructive ? palette.danger : palette.primary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(DopaminePressStyle())
                }
            }
            .background(DopaminePanelSurface(cornerRadius: 16))
            .frame(maxWidth: 310)
            .padding(.horizontal, 30)
            .shadow(color: Color.black.opacity(0.30), radius: 30, y: 12)
            .transition(.scale(scale: 0.92).combined(with: .opacity))
        }
    }
}

struct ToastView: View {
    let message: String

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        Text(message)
            .font(.system(size: 13, weight: .medium))
            .foregroundColor(palette.primary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .background(DopaminePanelSurface(cornerRadius: 14))
            .shadow(color: Color.black.opacity(0.22), radius: 14, y: 6)
            .padding(.horizontal, 30)
            .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
