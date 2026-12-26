
import SwiftUI
import UIKit

struct SearchView: View {

    @State private var searchText = ""
    @State private var selectedTag: String? = nil
    @State private var selectedPalette: SearchPalette? = nil

    private let background = Color(hex: "080D18")
    private let surface = Color(hex: "111C2D")
    private let accent = Color(hex: "3682F6")

    private let popularTags = [
        "nature", "sunset", "ocean",
        "pastel", "vintage", "dark",
        "neon", "earth", "minimal"
    ]

    private let palettes: [SearchPalette] = [
        SearchPalette(
            name: "Ocean Vibes",
            colors: ["3682F6", "38BDF8", "67E8F9", "99F6E4"],
            tags: ["nature", "ocean", "blue", "minimal"]
        ),
        SearchPalette(
            name: "Sunset",
            colors: ["F472B6", "FB7185", "FB923C", "FDE68A"],
            tags: ["sunset", "warm", "pastel"]
        ),
        SearchPalette(
            name: "Forest",
            colors: ["047857", "10B981", "6EE7B7", "D1FAE5"],
            tags: ["nature", "earth", "green"]
        ),
        SearchPalette(
            name: "Pastel Dream",
            colors: ["FBCFE8", "C4B5FD", "A5F3FC", "FDE68A"],
            tags: ["pastel", "soft", "minimal"]
        ),
        SearchPalette(
            name: "Neon Lights",
            colors: ["D946EF", "8B5CF6", "3B82F6", "22D3EE"],
            tags: ["neon", "dark", "modern"]
        ),
        SearchPalette(
            name: "Earth Tones",
            colors: ["78350F", "B45309", "D6A66A", "F5E6CC"],
            tags: ["earth", "vintage", "nature"]
        )
    ]

    private var filteredPalettes: [SearchPalette] {
        palettes.filter { palette in
            let matchesSearch =
                searchText.isEmpty ||
                palette.name.localizedCaseInsensitiveContains(searchText) ||
                palette.tags.contains {
                    $0.localizedCaseInsensitiveContains(searchText)
                }

            let matchesTag = selectedTag == nil ||
                palette.tags.contains(selectedTag!)

            return matchesSearch && matchesTag
        }
    }

    var body: some View {
        ZStack {
            background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 25) {
                    header
                    searchBar
                    popularTagsSection
                    resultsSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)
                .padding(.bottom, 35)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(item: $selectedPalette) { palette in
            searchPaletteDetail(palette)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Search")
                .font(.system(size: 31, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("Find the perfect colors for your next idea.")
                .font(.system(size: 13))
                .foregroundStyle(Color(hex: "91A5C5"))
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 11) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color(hex: "91A5C5"))

            TextField("Search by name or tag...", text: $searchText)
                .font(.system(size: 14))
                .foregroundStyle(.white)
                .tint(accent)
                .submitLabel(.search)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color(hex: "71839F"))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 15)
        .frame(height: 49)
        .background(surface, in: RoundedRectangle(cornerRadius: 15))
        .overlay {
            RoundedRectangle(cornerRadius: 15)
                .strokeBorder(.white.opacity(0.07))
        }
    }

    // MARK: - Popular Tags

    private var popularTagsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Popular Tags")

            LazyVGrid(
                columns: [
                    GridItem(.adaptive(minimum: 75), spacing: 9)
                ],
                alignment: .leading,
                spacing: 10
            ) {
                ForEach(popularTags, id: \.self) { tag in
                    tagButton(tag)
                }
            }
        }
    }

    private func tagButton(_ tag: String) -> some View {
        let isSelected = selectedTag == tag

        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTag = isSelected ? nil : tag
            }
        } label: {
            HStack(spacing: 5) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9, weight: .bold))
                }

                Text(tag)
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundStyle(
                isSelected ? .white : Color(hex: "B1C0D5")
            )
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(minWidth: 65)
            .background {
                Capsule()
                    .fill(isSelected ? accent : surface)
            }
            .overlay {
                Capsule()
                    .strokeBorder(.white.opacity(isSelected ? 0 : 0.07))
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Results

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                sectionTitle(
                    selectedTag == nil
                        ? "All Palettes"
                        : "#\(selectedTag!)"
                )

                Spacer()

                Text("\(filteredPalettes.count) results")
                    .font(.system(size: 11))
                    .foregroundStyle(Color(hex: "91A5C5"))
            }

            if filteredPalettes.isEmpty {
                ContentUnavailableView.search(text: searchText.isEmpty ? (selectedTag ?? "") : searchText)
                    .foregroundStyle(.white)
                    .padding(.top, 25)
            } else {
                LazyVStack(spacing: 11) {
                    ForEach(filteredPalettes) { palette in
                        Button {
                            selectedPalette = palette
                        } label: {
                            resultRow(palette)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func resultRow(_ palette: SearchPalette) -> some View {
        HStack(spacing: 13) {
            VStack(spacing: 0) {
                ForEach(
                    Array(palette.colors.enumerated()),
                    id: \.offset
                ) { _, hex in
                    Color(hex: hex)
                        .frame(width: 60, height: 16)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 5) {
                Text(palette.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)

                Text(palette.tags.map { "#\($0)" }.joined(separator: " "))
                    .font(.system(size: 10))
                    .foregroundStyle(Color(hex: "91A5C5"))
                    .lineLimit(1)

                Text("\(palette.colors.count) colors")
                    .font(.system(size: 10))
                    .foregroundStyle(Color(hex: "77A9FF"))
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color(hex: "71839F"))
        }
        .padding(12)
        .background(surface, in: RoundedRectangle(cornerRadius: 17))
        .overlay {
            RoundedRectangle(cornerRadius: 17)
                .strokeBorder(.white.opacity(0.06))
        }
    }

    // MARK: - Palette Detail

    private func searchPaletteDetail(_ palette: SearchPalette) -> some View {
        ZStack {
            background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(palette.name)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    HStack(spacing: 5) {
                        ForEach(
                            Array(palette.colors.enumerated()),
                            id: \.offset
                        ) { _, hex in
                            Color(hex: hex)
                                .frame(height: 115)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }

                    ForEach(palette.colors, id: \.self) { hex in
                        HStack {
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 28, height: 28)

                            Text("#\(hex)")
                                .font(.system(.body, design: .monospaced))
                                .foregroundStyle(.white)

                            Spacer()

                            Button {
                                UIPasteboard.general.string = "#\(hex)"
                            } label: {
                                Image(systemName: "doc.on.doc")
                                    .foregroundStyle(Color(hex: "91A5C5"))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Button {
                        UIPasteboard.general.string = palette.colors
                            .map { "#\($0)" }
                            .joined(separator: "\n")
                    } label: {
                        Text("Copy All Colors")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(accent, in: RoundedRectangle(cornerRadius: 15))
                    }
                    .buttonStyle(.plain)
                }
                .padding(22)
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Shared Section Title

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
    }
}

// MARK: - Search Palette Model

private struct SearchPalette: Identifiable {
    let id = UUID()
    let name: String
    let colors: [String]
    let tags: [String]
}

#Preview {
    SearchView()
}
