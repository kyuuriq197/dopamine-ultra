import SwiftUI
import UIKit

struct CreditsView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dopaminePalette) private var palette

    private let sourceURL = URL(string: "https://github.com/kyuuriq197/dopamine-ultra")!
    private let originalURL = URL(string: "https://github.com/opa334/Dopamine")!

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                about
                aboutSection
                linksSection
                thanksSection
                disclaimer
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 26)
        }
    }

    private var about: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 14) {
                Image("DopamineUltraIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .background(
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(Color.white.opacity(0.04))
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text(model.t("app.title"))
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundColor(palette.primary)
                    Text(model.tf("launch.version", model.appVersion, model.appBuild))
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(palette.secondary)
                    DopamineTag(text: model.t("main.simulatorBadge"))
                        .padding(.top, 2)
                }

                Spacer(minLength: 4)
            }

            Text(model.t("credits.description"))
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(palette.secondary)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            DopamineSectionHeader(title: model.t("credits.about"))

            VStack(spacing: 0) {
                DopamineInfoRow(title: model.t("credits.developer"),
                                value: "kyuuriq",
                                systemImage: "person.crop.circle")
                rowSeparator
                DopamineInfoRow(title: model.t("credits.project"),
                                value: model.t("app.title"),
                                systemImage: "app.badge")
                rowSeparator
                DopamineInfoRow(title: model.t("credits.version"),
                                value: "\(model.appVersion) (\(model.appBuild))",
                                systemImage: "number")
            }
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(palette.field)
            )
        }
    }

    private var linksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            DopamineSectionHeader(title: model.t("credits.links"))

            VStack(spacing: 0) {
                linkRow(title: model.t("credits.sourceCode"),
                        icon: "chevron.left.forwardslash.chevron.right",
                        external: true,
                        action: { open(sourceURL) })
                rowSeparator
                linkRow(title: model.t("credits.original"),
                        icon: "arrow.up.heart",
                        external: true,
                        action: { open(originalURL) })
                rowSeparator
                linkRow(title: model.t("credits.license"),
                        icon: "doc.text",
                        external: false,
                        action: {
                            Haptics.light()
                            model.openSheet(.license)
                        })
            }
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(palette.field)
            )
        }
    }

    private var thanksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            DopamineSectionHeader(title: model.t("credits.thanks"))

            VStack(spacing: 0) {
                DopamineInfoRow(title: "Dopamine",
                                value: "opa334",
                                systemImage: "heart")
                rowSeparator
                DopamineInfoRow(title: model.t("credits.uiDesign"),
                                value: "tomt000, sourcelocation, xerus",
                                systemImage: "paintbrush")
                rowSeparator
                DopamineInfoRow(title: "ElleKit",
                                value: "évelyne",
                                systemImage: "shippingbox")
            }
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(palette.field)
            )

            Text(model.t("credits.thanksBody"))
                .font(.system(size: 10.5, weight: .regular))
                .foregroundColor(palette.tertiary)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var disclaimer: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(palette.secondary)
                .padding(.top, 1)

            Text(model.t("credits.disclaimer"))
                .font(.system(size: 10.5, weight: .regular))
                .foregroundColor(palette.secondary)
                .lineSpacing(2.5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(palette.field)
        )
    }

    private func linkRow(title: String,
                         icon: String,
                         external: Bool,
                         action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            DopamineInfoRow(title: title,
                            systemImage: icon,
                            showsExternalLink: external,
                            showsChevron: !external)
                .accessibilityElement(children: .combine)
        }
        .buttonStyle(DopaminePressStyle())
        .accessibilityHint(external ? model.t("credits.opensInSafari") : "")
    }

    private var rowSeparator: some View {
        Rectangle()
            .fill(palette.separator)
            .frame(height: 1)
            .padding(.leading, 34)
    }

    private func open(_ url: URL) {
        Haptics.light()
        UIApplication.shared.open(url)
    }
}
