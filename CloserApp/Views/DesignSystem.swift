import SwiftUI
import UIKit

extension Color {
    /// Brand indigo for text, icons and tint. Lightens at night so it stays readable.
    static let closerIndigo = Color(light: (0.24, 0.22, 0.46), dark: (0.68, 0.66, 0.96))
    /// Filled surfaces behind white text, such as the primary button.
    static let closerIndigoFill = Color(light: (0.24, 0.22, 0.46), dark: (0.36, 0.33, 0.68))
    static let closerCream = Color(light: (0.97, 0.95, 0.89), dark: (0.11, 0.10, 0.15))
    static let closerLavender = Color(light: (0.86, 0.84, 0.94), dark: (0.22, 0.20, 0.33))
    static let closerBackground = Color(light: (0.98, 0.97, 0.94), dark: (0.07, 0.07, 0.10))
    static let closerCard = Color(light: (1.0, 1.0, 1.0), dark: (0.14, 0.13, 0.19))
    static let closerInk = Color(light: (0.15, 0.14, 0.24), dark: (0.93, 0.92, 0.97))
    static let closerGold = Color(light: (0.67, 0.47, 0.17), dark: (0.90, 0.72, 0.40))
    static let closerSage = Color(light: (0.29, 0.48, 0.40), dark: (0.56, 0.78, 0.68))

    /// UIKit may resolve dynamic colours off the main thread, so the provider must not be main-actor isolated.
    nonisolated init(light: (Double, Double, Double), dark: (Double, Double, Double)) {
        self.init(uiColor: UIColor { @Sendable traits in
            let rgb = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: rgb.0, green: rgb.1, blue: rgb.2, alpha: 1)
        })
    }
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
            .background(Color.closerIndigoFill.opacity(configuration.isPressed ? 0.78 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .scaleEffect(reduceMotion ? 1 : (configuration.isPressed ? 0.98 : 1))
    }
}
