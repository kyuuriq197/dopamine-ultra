import SwiftUI

struct BackgroundView: View {
    let theme: DopamineTheme
    let palette: DopaminePalette

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black

                Image(theme.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width + 90,
                           height: proxy.size.height + 190)
                    .clipped()

                if palette.isLight {
                    Color.white.opacity(0.52)
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.16),
                            Color.white.opacity(0.00),
                            Color.white.opacity(0.24)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                } else {
                    LinearGradient(
                        colors: [
                            Color.black.opacity(0.18),
                            Color.black.opacity(0.02),
                            Color.black.opacity(0.28)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 0.35), value: theme.key)
    }
}
