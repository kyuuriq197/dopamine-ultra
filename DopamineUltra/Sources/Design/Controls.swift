import SwiftUI

/// The centred, inset modal used by Dopamine for Settings and Credits.
struct DopamineModal<Content: View>: View {
    let title: String
    let closeLabel: String
    let onClose: () -> Void
    private let content: Content

    @Environment(\.dopaminePalette) private var palette

    init(title: String,
         closeLabel: String,
         onClose: @escaping () -> Void,
         @ViewBuilder content: () -> Content) {
        self.title = title
        self.closeLabel = closeLabel
        self.onClose = onClose
        self.content = content()
    }

    var body: some View {
        GeometryReader { proxy in
            let compact = proxy.size.height < 700
            let width = min(max(proxy.size.width - 60, 240), 600)
            let height = proxy.size.height * (compact ? 0.80 : 0.70)

            ZStack {
                palette.scrim
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onClose)

                VStack(spacing: 0) {
                    DopamineModalHeader(title: title,
                                        closeLabel: closeLabel,
                                        onClose: onClose)
                    content
                }
                .frame(width: width, height: height)
                .background(DopaminePanelSurface(cornerRadius: 24))
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(Color.white.opacity(palette.isLight ? 0.55 : 0.08),
                                      lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(palette.isLight ? 0.20 : 0.42),
                        radius: 36, x: 0, y: 16)
                .transition(.scale(scale: 0.90).combined(with: .opacity))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct SegmentOption: Identifiable, Equatable {
    let id: String
    let title: String
}

struct DopamineSegmentedControl: View {
    let options: [SegmentOption]
    @Binding var selection: String

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        HStack(spacing: 2) {
            ForEach(options) { option in
                let isSelected = option.id == selection
                Button {
                    guard !isSelected else { return }
                    Haptics.light()
                    withAnimation(.easeOut(duration: 0.18)) {
                        selection = option.id
                    }
                } label: {
                    Text(option.title)
                        .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? palette.primary : palette.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity)
                        .frame(height: 34)
                        .background(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(isSelected ? palette.primary.opacity(0.13) : Color.clear)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(DopaminePressStyle())
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(3)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(palette.field)
        )
    }
}

struct DopamineToggleRow: View {
    let title: String
    @Binding var isOn: Bool

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(title)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(palette.primary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(palette.accent)
                .accessibilityLabel(title)
        }
        .frame(minHeight: 42)
    }
}

struct DopamineChoiceRow: View {
    let title: String
    var subtitle: String? = nil
    var systemImage: String? = nil
    var badge: String? = nil
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack(alignment: .top, spacing: 12) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(isSelected ? palette.primary : palette.secondary)
                        .frame(width: 24, height: 24)
                        .background(
                            Circle().fill(palette.primary.opacity(isSelected ? 0.12 : 0.06))
                        )
                        .padding(.top, 1)
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 7) {
                        Text(title)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(palette.primary)
                        if let badge {
                            Text(badge)
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundColor(palette.accent)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(palette.accent.opacity(0.12)))
                        }
                    }
                    if let subtitle {
                        Text(subtitle)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(palette.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Spacer(minLength: 8)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 19, weight: .regular))
                    .foregroundColor(isSelected ? palette.primary : palette.tertiary)
                    .padding(.top, 1)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 10)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? palette.field : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(isSelected ? palette.primary.opacity(0.13) : Color.clear,
                                  lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(DopaminePressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct DopamineOutlineButton: View {
    let title: String
    let systemImage: String
    var destructive: Bool = false
    let action: () -> Void

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 14, weight: .medium))
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundColor(destructive ? palette.danger : palette.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder((destructive ? palette.danger : palette.primary).opacity(0.20),
                                  lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(DopaminePressStyle())
    }
}

struct DopaminePrimaryButton: View {
    let title: String
    let systemImage: String
    var enabled: Bool = true
    let action: () -> Void

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        Button {
            guard enabled else { return }
            Haptics.light()
            action()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 14, weight: .medium))
                Text(title)
                    .font(.system(size: 17, weight: .regular))
            }
            .foregroundColor(palette.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(palette.isLight ? Color.white.opacity(enabled ? 0.72 : 0.36)
                                          : Color.white.opacity(enabled ? 0.16 : 0.07))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(palette.primary.opacity(enabled ? 0.16 : 0.08),
                                  lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(DopaminePressStyle())
        .opacity(enabled ? 1 : 0.72)
    }
}

struct DopamineTag: View {
    let text: String
    var prominent: Bool = false

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 8.5, weight: .heavy))
            .tracking(1.2)
            .foregroundColor(palette.primary.opacity(prominent ? 0.85 : 0.68))
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .background(
                Capsule(style: .continuous)
                    .fill(palette.primary.opacity(prominent ? 0.12 : 0.07))
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(palette.primary.opacity(0.20), lineWidth: 1)
            )
    }
}

struct DopamineStatusDot: View {
    let state: ComponentState

    @Environment(\.dopaminePalette) private var palette

    private var color: Color {
        switch state {
        case .idle: return palette.tertiary
        case .working: return palette.warning
        case .ready: return palette.success
        case .failed: return palette.danger
        }
    }

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 6, height: 6)
            .overlay(
                Circle()
                    .stroke(color.opacity(0.35), lineWidth: 3)
                    .scaleEffect(state == .working ? 1.8 : 1.0)
                    .opacity(state == .working ? 0.8 : 0)
            )
            .accessibilityHidden(true)
    }
}

struct DopamineProgressBar: View {
    let value: Double

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(palette.primary.opacity(0.10))
                Capsule()
                    .fill(palette.primary.opacity(0.70))
                    .frame(width: CGFloat(max(0, min(1, value))) * proxy.size.width)
                    .animation(.easeOut(duration: 0.35), value: value)
            }
        }
        .frame(height: 2)
        .accessibilityHidden(true)
    }
}

/// A row used for links and read-only values inside Credits and Environment.
struct TopRoundedRectangle: InsettableShape {
    var radius: CGFloat
    var insetAmount: CGFloat = 0

    func inset(by amount: CGFloat) -> TopRoundedRectangle {
        var copy = self
        copy.insetAmount += amount
        return copy
    }

    func path(in rect: CGRect) -> Path {
        let rect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let corner = min(radius, min(rect.width, rect.height) / 2)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + corner))
        path.addQuadCurve(to: CGPoint(x: rect.minX + corner, y: rect.minY),
                          control: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - corner, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + corner),
                          control: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct DopamineInfoRow: View {
    let title: String
    var value: String? = nil
    var systemImage: String? = nil
    var showsExternalLink: Bool = false
    var showsChevron: Bool = false
    var highlighted: Bool = false

    @Environment(\.dopaminePalette) private var palette

    var body: some View {
        HStack(spacing: 12) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(highlighted ? palette.accent : palette.secondary)
                    .frame(width: 22)
            }
            Text(title)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(palette.primary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            if let value {
                Text(value)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(palette.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(palette.tertiary)
            }
            if showsExternalLink {
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(palette.tertiary)
            }
        }
        .frame(minHeight: 42)
        .contentShape(Rectangle())
    }
}
