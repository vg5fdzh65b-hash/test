import SwiftUI
import UniformTypeIdentifiers

/// A 4:5 image of today's Psalm for messages and stories. It contains no personal data.
struct PsalmShareCard: View {
    let text: String
    let citation: String
    let theme: String
    let season: LiturgicalSeason
    let naturalSeason: NaturalSeason

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [naturalSeason.shareTint, season.deepColor, Color(red: 0.06, green: 0.05, blue: 0.10)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 44) {
                HStack(spacing: 14) {
                    Image(systemName: "text.book.closed.fill")
                    Text(theme.uppercased())
                        .tracking(4)
                }
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.white.opacity(0.8))

                Text(text)
                    .font(.system(size: text.count > 120 ? 64 : 76, weight: .medium, design: .serif))
                    .foregroundStyle(.white)
                    .lineSpacing(12)
                    .minimumScaleFactor(0.5)

                Text(citation)
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))

                Spacer(minLength: 0)

                HStack(spacing: 14) {
                    Image(systemName: "rays")
                    Text("Closer · A Daily Journey with God")
                }
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(.white.opacity(0.75))
            }
            .padding(96)
        }
        .frame(width: 1080, height: 1350)
    }
}

/// Renders the card only when someone actually shares it.
nonisolated struct PsalmShareImage: Transferable, Sendable {
    let text: String
    let citation: String
    let theme: String
    let season: LiturgicalSeason
    let naturalSeason: NaturalSeason

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { item in
            try await item.pngData()
        }
        .suggestedFileName("Closer-Psalm.png")
    }

    @MainActor
    private func pngData() throws -> Data {
        let renderer = ImageRenderer(
            content: PsalmShareCard(
                text: text,
                citation: citation,
                theme: theme,
                season: season,
                naturalSeason: naturalSeason
            )
            .environment(\.colorScheme, .dark)
        )
        renderer.scale = 1
        renderer.isOpaque = true
        guard let data = renderer.uiImage?.pngData() else {
            throw CocoaError(.fileWriteUnknown)
        }
        return data
    }
}

private extension NaturalSeason {
    /// Darkened season tint so white text keeps at least 4.5:1 at the top of the card.
    var shareTint: Color {
        switch self {
        case .spring: Color(red: 0.20, green: 0.38, blue: 0.24)
        case .summer: Color(red: 0.48, green: 0.33, blue: 0.10)
        case .autumn: Color(red: 0.45, green: 0.20, blue: 0.09)
        case .winter: Color(red: 0.15, green: 0.32, blue: 0.42)
        }
    }
}
