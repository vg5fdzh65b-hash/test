import SwiftUI

extension Color {
    static let closerIndigo = Color(red: 0.24, green: 0.22, blue: 0.46)
    static let closerCream = Color(red: 0.97, green: 0.95, blue: 0.89)
    static let closerLavender = Color(red: 0.86, green: 0.84, blue: 0.94)
    static let closerBackground = Color(red: 0.98, green: 0.97, blue: 0.94)
    static let closerInk = Color(red: 0.15, green: 0.14, blue: 0.24)
    static let closerGold = Color(red: 0.67, green: 0.47, blue: 0.17)
    static let closerSage = Color(red: 0.29, green: 0.48, blue: 0.40)
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 15)
            .frame(maxWidth: .infinity)
            .background(Color.closerIndigo.opacity(configuration.isPressed ? 0.78 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .scaleEffect(reduceMotion ? 1 : (configuration.isPressed ? 0.98 : 1))
    }
}
