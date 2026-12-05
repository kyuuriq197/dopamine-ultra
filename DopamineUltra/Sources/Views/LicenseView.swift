import SwiftUI

struct LicenseView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dopaminePalette) private var palette

    private static let licenseText: String = {
        guard let url = Bundle.main.url(forResource: "THIRD_PARTY_DOPAMINE_LICENSE",
                                        withExtension: "md"),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            return "MIT License\n\nCopyright (c) 2023-2024 Lars Fröder (opa334)\n\n"
                + "The full license text is included in the application bundle."
        }
        return text
    }()

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(palette.secondary)
                        .padding(.top, 1)

                    Text(model.t("license.note"))
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(palette.secondary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(palette.field)
                )

                Rectangle()
                    .fill(palette.separator)
                    .frame(height: 1)

                Text(Self.licenseText)
                    .font(.system(size: 10.5, weight: .regular, design: .monospaced))
                    .foregroundColor(palette.primary.opacity(0.80))
                    .lineSpacing(3)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)

                Text(model.t("license.footer"))
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(palette.tertiary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 26)
        }
    }
}
