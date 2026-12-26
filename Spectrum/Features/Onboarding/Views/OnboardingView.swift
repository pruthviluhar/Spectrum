import SwiftUI

struct OnboardingView: View {

    @State private var currentPage = 0
    let finish: () -> Void

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Create Beautiful\nColor Palettes",
            subtitle: "Build custom palettes, extract from photos, check contrast and more.",
            colors: ["F97316", "FB7185", "A78BFA", "6366F1", "312E81"],
            style: 0
        ),
        OnboardingPage(
            title: "Extract from Photos",
            subtitle: "Turn any photo into a stunning 5-color palette using smart clustering.",
            colors: ["FDE68A", "F59E0B", "EA580C", "9A3412", "431407"],
            style: 1
        ),
        OnboardingPage(
            title: "Check Contrast",
            subtitle: "Ensure your colors meet WCAG accessibility standards for better readability.",
            colors: ["22C55E", "14B8A6", "0EA5E9", "6366F1", "A855F7"],
            style: 2
        ),
        OnboardingPage(
            title: "Export for Developers",
            subtitle: "Get your palettes in CSS, SwiftUI, Android XML, JSON and more.",
            colors: ["3B82F6", "6366F1", "A855F7", "0EA5E9", "14B8A6"],
            style: 3
        ),
    ]

    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.045, blue: 0.09)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                HStack {
                    Text("SPECTRUM")
                        .font(.system(size: 14, weight: .bold))
                        .tracking(3)
                        .foregroundStyle(.white)

                    Spacer()

                    Button("Skip") {
                        finish()
                    }
                    .foregroundStyle(.white.opacity(0.65))
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)

                TabView(selection: $currentPage) {
                    ForEach(pages.indices, id: \.self) { index in
                        ScrollView { pageContent(index) }
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                VStack(spacing: 28) {

                    HStack(spacing: 9) {
                        ForEach(pages.indices, id: \.self) { index in
                            Button {
                                withAnimation(.easeInOut) {
                                    currentPage = index
                                }
                            } label: {
                                Capsule()
                                    .fill(
                                        currentPage == index
                                            ? Color.blue
                                            : Color.white.opacity(0.25)
                                    )
                                    .frame(
                                        width: currentPage == index ? 22 : 7,
                                        height: 7
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Go to page \(index + 1)")
                        }
                    }

                    HStack(spacing: 12) {

                        if currentPage > 0 {
                            Button {
                                withAnimation {
                                    currentPage -= 1
                                }
                            } label: {
                                Image(systemName: "arrow.left")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .frame(width: 54, height: 54)
                                    .background(.white.opacity(0.10))
                                    .clipShape(Circle())
                            }
                        }

                        Button {
                            if currentPage < pages.count - 1 {
                                withAnimation {
                                    currentPage += 1
                                }
                            } else {
                                finish()
                            }
                        } label: {
                            HStack {
                                Spacer()

                                Text(
                                    currentPage == pages.count - 1
                                        ? "Get Started"
                                        : "Next"
                                )

                                Image(
                                    systemName: currentPage == pages.count - 1
                                        ? "checkmark"
                                        : "arrow.right"
                                )

                                Spacer()
                            }
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color.black)
                            .frame(height: 54)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
        }
        .preferredColorScheme(.dark)

    }

    @ViewBuilder
    private func pageContent(_ index: Int) -> some View {
        let page = pages[index]

        VStack(spacing: 0) {

            Spacer(minLength: 20)

            illustration(for: page)
                .frame(height: 300)
                .padding(.horizontal, 24)

            Spacer(minLength: 28)

            VStack(alignment: .leading, spacing: 14) {
                Text(page.title)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)

                Text(page.subtitle)
                    .font(.system(size: 15))
                    .foregroundStyle(.white.opacity(0.65))
                    .lineSpacing(5)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)

            Spacer(minLength: 35)
        }
    }

    @ViewBuilder
    private func illustration(for page: OnboardingPage) -> some View {
        switch page.style {

        case 0:
            // Abstract colorful palette
            ZStack {
                RoundedRectangle(cornerRadius: 32)
                    .fill(Color(red: 0.06, green: 0.10, blue: 0.19))

                Circle()
                    .fill(Color(hex: page.colors[0]))
                    .frame(width: 180, height: 180)
                    .blur(radius: 45)
                    .offset(x: -45, y: -25)
                    .opacity(0.75)

                Circle()
                    .fill(Color(hex: page.colors[3]))
                    .frame(width: 180, height: 180)
                    .blur(radius: 45)
                    .offset(x: 45, y: 30)
                    .opacity(0.75)

                HStack(spacing: 0) {
                    ForEach(page.colors, id: \.self) { hex in
                        Color(hex: hex)
                    }
                }
                .frame(height: 110)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .padding(22)
            }

        case 1:
            // Photo extraction preview
            ZStack {
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color(hex: "162A45"))

                Image(systemName: "mountain.2.fill")
                    .font(.system(size: 130))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(hex: "7DD3FC"),
                                Color(hex: "2563EB"),
                                Color(hex: "064E3B"),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                VStack {
                    Spacer()

                    HStack(spacing: 0) {
                        ForEach(page.colors, id: \.self) { hex in
                            Color(hex: hex)
                        }
                    }
                    .frame(height: 48)
                    .clipShape(
                        UnevenRoundedRectangle(
                            bottomLeadingRadius: 24,
                            bottomTrailingRadius: 24
                        )
                    )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 28))

        case 2:
            // Contrast preview
            HStack(spacing: 14) {
                contrastCard(background: .white, foreground: .black, passed: true)
                contrastCard(background: Color(hex: "252C43"), foreground: Color(hex: "59627A"), passed: false)
            }

        default:
            // Developer export preview
            VStack(spacing: 16) {
                HStack(spacing: 14) {
                    exportTile("chevron.left.forwardslash.chevron.right")
                    exportTile("doc.text")
                }

                HStack(spacing: 14) {
                    exportTile("swift")
                    exportTile("curlybraces")
                    exportTile("photo")
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(hex: "111D32"))
            .clipShape(RoundedRectangle(cornerRadius: 28))
        }
    }

    private func contrastCard(
        background: Color,
        foreground: Color,
        passed: Bool
    ) -> some View {
        VStack(spacing: 24) {
            Text("Aa")
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(foreground)

            Image(systemName: passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 25))
                .foregroundStyle(passed ? .green : .red)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 170)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func exportTile(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 25, weight: .medium))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 70)
            .background(Color(hex: "26334D"))
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

private struct OnboardingPage {
    let title: String
    let subtitle: String
    let colors: [String]
    let style: Int
}

#Preview {
    OnboardingView {}
}
