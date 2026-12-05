import SwiftUI

struct PackageManagerPickerView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dopaminePalette) private var palette

    private var hasSelection: Bool {
        !model.selectedManagers.isEmpty
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                palette.scrim
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        Haptics.light()
                        model.cancelPackageSelection()
                    }

                VStack(spacing: 0) {
                    header
                    content
                }
                .frame(width: min(max(proxy.size.width - 48, 240), 360))
                .background(DopaminePanelSurface(cornerRadius: 20))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(Color.white.opacity(palette.isLight ? 0.55 : 0.10),
                                      lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(palette.isLight ? 0.18 : 0.40),
                        radius: 30, x: 0, y: 12)
                .padding(.horizontal, 24)
                .transition(.scale(scale: 0.92).combined(with: .opacity))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var header: some View {
        ZStack {
            Text(model.t("pkg.title"))
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(palette.primary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 38)

            HStack {
                Spacer()
                Button {
                    Haptics.light()
                    model.cancelPackageSelection()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(palette.secondary)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(palette.field))
                        .contentShape(Circle())
                }
                .buttonStyle(DopaminePressStyle())
                .accessibilityLabel(model.t("pkg.cancel"))
            }
            .padding(.horizontal, 16)
        }
        .padding(.top, 18)
        .padding(.bottom, 8)
    }

    private var content: some View {
        VStack(spacing: 16) {
            Text(model.t("pkg.message"))
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(palette.secondary)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 4)

            HStack(spacing: 16) {
                ForEach(PackageManagerOption.all) { manager in
                    managerCard(manager)
                }
            }

            HStack(spacing: 6) {
                if hasSelection {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(palette.success)
                    Text(model.tf("pkg.selectedCount", model.selectedManagers.count))
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(palette.secondary)
                } else {
                    Image(systemName: "exclamationmark.circle")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(palette.danger)
                    Text(model.t("pkg.required"))
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(palette.danger)
                }
            }
            .frame(height: 18)
            .animation(.easeOut(duration: 0.18), value: hasSelection)

            DopaminePrimaryButton(title: model.t("pkg.continue"),
                                  systemImage: "arrow.right",
                                  enabled: hasSelection,
                                  action: {
                                      model.finishPackageSelection()
                                  })
                .disabled(!hasSelection)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 22)
    }

    private func managerCard(_ manager: PackageManagerOption) -> some View {
        let isSelected = model.selectedManagers.contains(manager.id)

        return Button {
            model.toggleManager(manager.id)
        } label: {
            VStack(spacing: 9) {
                Image(manager.assetName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
                    )

                HStack(spacing: 5) {
                    Text(manager.name)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(palette.primary)

                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(isSelected ? palette.primary : palette.tertiary)
                }

                if manager.id == PackageManagerOption.all.first?.id {
                    Text(model.t("pkg.recommended"))
                        .font(.system(size: 8, weight: .semibold))
                        .tracking(0.4)
                        .foregroundColor(palette.accent)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(palette.accent.opacity(0.12)))
                } else {
                    Color.clear
                        .frame(height: 15)
                }
            }
            .frame(width: 110, height: 138)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? palette.field : palette.primary.opacity(0.035))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isSelected ? palette.primary.opacity(0.28) : Color.white.opacity(0.07),
                                  lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(DopaminePressStyle())
        .accessibilityLabel(manager.name)
        .accessibilityValue(isSelected ? model.t("pkg.selectedCount") : "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
