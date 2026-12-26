
import SwiftUI

struct SpectrumTabBar: View {

    @Binding var selectedTab: Int
    var onCreateTap: () -> Void

    @Namespace private var glassNamespace
    @State private var pressedTab: Int? = nil
    @State private var dragOffset: CGSize = .zero

    private let accent = Color(hex: "3682F6")

    private let tabs: [(title: String, icon: String)] = [
        ("Home", "house.fill"),
        ("Library", "square.grid.2x2.fill"),
        ("Explore", "safari.fill"),
        ("Profile", "person.crop.circle.fill")
    ]

    var body: some View {
        HStack(spacing: 5) {
            tabButton(index: 0)

            tabButton(index: 1)

            createButton

            tabButton(index: 2)

            tabButton(index: 3)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 9)
        .background {
            glassBackground
        }
        .overlay {
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.38),
                            .white.opacity(0.08),
                            .white.opacity(0.18)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
                .allowsHitTesting(false)
        }
        .shadow(
            color: .black.opacity(0.24),
            radius: 22,
            x: 0,
            y: 12
        )
        .offset(
            x: dragOffset.width,
            y: dragOffset.height
        )
        .gesture(
            DragGesture(minimumDistance: 12)
                .onChanged { value in
                    withAnimation(.interactiveSpring(response: 0.25, dampingFraction: 0.8)) {
                        dragOffset = CGSize(
                            width: min(max(value.translation.width, -12), 12),
                            height: min(max(value.translation.height, -8), 8)
                        )
                    }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.62)) {
                        dragOffset = .zero
                    }
                }
        )
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 5)
        .animation(
            .spring(response: 0.34, dampingFraction: 0.72),
            value: selectedTab
        )
    }

    // MARK: - Native Glass Background

    @ViewBuilder
    private var glassBackground: some View {
        if #available(iOS 26.0, *) {
            Capsule()
                .fill(.clear)
                .glassEffect(.regular, in: Capsule())
        } else {
            Capsule()
                .fill(.ultraThinMaterial)
                .background {
                    Capsule()
                        .fill(Color(hex: "101A2A").opacity(0.42))
                }
        }
    }

    // MARK: - Tab Button

    private func tabButton(index: Int) -> some View {
        let isSelected = selectedTab == index
        let tab = tabs[index]

        return Button {
            guard selectedTab != index else { return }

            withAnimation(.spring(response: 0.34, dampingFraction: 0.72)) {
                selectedTab = index
            }
        } label: {
            VStack(spacing: 5) {
                ZStack {
                    if isSelected {
                        Capsule()
                            .fill(accent.opacity(0.16))
                            .frame(width: 54, height: 34)
                            .overlay {
                                Capsule()
                                    .strokeBorder(
                                        .white.opacity(0.14),
                                        lineWidth: 0.7
                                    )
                            }
                            .matchedGeometryEffect(
                                id: "SpectrumSelectedGlass",
                                in: glassNamespace
                            )
                    }

                    Image(systemName: tab.icon)
                        .font(.system(size: 18, weight: isSelected ? .semibold : .regular))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(
                            isSelected
                                ? Color.white
                                : Color.white.opacity(0.64)
                        )
                        .frame(width: 54, height: 34)
                        .scaleEffect(pressedTab == index ? 0.88 : 1)
                }

                Text(tab.title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(
                        isSelected
                            ? Color.white
                            : Color.white.opacity(0.58)
                    )
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    pressedTab = index
                }
                .onEnded { _ in
                    pressedTab = nil
                }
        )
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: - Raised Create Button

    private var createButton: some View {
        Button {
            onCreateTap()
        } label: {
            VStack(spacing: 5) {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 48)
                    .background {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "579BFF"),
                                        Color(hex: "2864F0")
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    .overlay {
                        Circle()
                            .strokeBorder(
                                .white.opacity(0.55),
                                lineWidth: 1
                            )
                    }
                    .shadow(
                        color: accent.opacity(0.42),
                        radius: 12,
                        x: 0,
                        y: 5
                    )
                    .scaleEffect(pressedTab == 4 ? 0.91 : 1)

                Text("Create")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.88))
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    pressedTab = 4
                }
                .onEnded { _ in
                    pressedTab = nil
                }
        )
        .accessibilityLabel("Create palette")
    }
}

#Preview {
    ZStack {
        Color(hex: "080D18")
            .ignoresSafeArea()

        VStack {
            Spacer()

            SpectrumTabBar(
                selectedTab: .constant(0),
                onCreateTap: {}
            )
        }
    }
}
