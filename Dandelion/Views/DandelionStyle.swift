import SwiftUI

enum DandelionStyle {
    static let stage = Color(red: 0.957, green: 0.957, blue: 0.949)
    static let inset = Color(red: 0.965, green: 0.961, blue: 0.953)
    static let ink = Color(red: 0.082, green: 0.082, blue: 0.082)
    static let muted = Color(red: 0.54, green: 0.54, blue: 0.54)
    static let success = Color(red: 0.102, green: 0.596, blue: 0.439)
    static let blue = Color(red: 0.275, green: 0.51, blue: 0.871)
    static let cardRadius: CGFloat = 24
}

struct DandelionCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: RoundedRectangle(cornerRadius: DandelionStyle.cardRadius, style: .continuous))
            .shadow(color: Color(red: 0.25, green: 0.23, blue: 0.19).opacity(0.055), radius: 18, x: 0, y: 7)
    }
}
