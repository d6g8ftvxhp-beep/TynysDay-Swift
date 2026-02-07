import SwiftUI

struct OnboardingView: View {
    let pages = OnboardingCopy.pages

    @State private var index: Int = 0
    let onFinish: () -> Void

    var body: some View {
        ZStack {
            TabView(selection: $index) {
                ForEach(Array(pages.enumerated()), id: \.offset) { i, page in
                    OnboardingPageView(page: page)
                        .tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .ignoresSafeArea()
        }
        .safeAreaInset(edge: .bottom) {
            ControlsBar(
                isLast: index == pages.count - 1,
                onSkip: { onFinish() },
                onContinue: {
                    if index < pages.count - 1 {
                        withAnimation { index += 1 }
                    } else {
                        onFinish()
                    }
                }
            )
            .background(Color.clear)
        }
    }
}

private struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        GeometryReader { proxy in
            let height = proxy.size.height
            // Reserve a dynamic bottom area for page dots + controls: ~22% of height, clamped
            let reservedBottom = min(max(height * 0.22, 90), 160)

            ZStack(alignment: .bottom) {
                Image(page.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
                    .ignoresSafeArea()

                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.black.opacity(0.0),
                        Color.black.opacity(0.35),
                        Color.black.opacity(0.75)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 10) {
                    Spacer(minLength: 0)

                    Text(page.title)
                        .font(.system(size: 22, weight: .semibold))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white)
                        .padding(.horizontal, 22)
                        .lineLimit(3)
                        .minimumScaleFactor(0.58)
                        .allowsTightening(true)

                    Text(page.subtitle)
                        .font(.system(size: 14, weight: .regular))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.horizontal, 26)
                        .lineLimit(4)
                        .minimumScaleFactor(0.58)
                        .allowsTightening(true)
                }
                .padding(.bottom, reservedBottom)
            }
        }
    }
}

private struct ControlsBar: View {
    let isLast: Bool
    let onSkip: () -> Void
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button(action: onSkip) {
                    Text("Пропустить")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.vertical, 10)
                        .padding(.horizontal, 10)
                }

                Spacer()

                Button(action: onContinue) {
                    Text(isLast ? "Начать" : "Продолжить")
                        .font(.system(size: 16, weight: .semibold))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.92))
                        .foregroundColor(.black)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 18)

            Rectangle()
                .fill(Color.clear)
                .frame(height: 8)
        }
        .padding(.bottom, 6)
    }
}
