import SwiftUI

/// 終端機風格的共用配色與字體。
enum Terminal {
    static let background = Color(red: 0.05, green: 0.06, blue: 0.08)
    static let panel = Color(red: 0.10, green: 0.11, blue: 0.14)
    static let border = Color.white.opacity(0.12)
    static let green = Color(red: 0.21, green: 0.90, blue: 0.40)
    static let dim = Color.white.opacity(0.55)

    static func mono(_ style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .monospaced).weight(weight)
    }
}

/// 閃爍的終端機游標。
struct BlinkingCursor: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = true

    var body: some View {
        Rectangle()
            .fill(Terminal.green)
            .frame(width: 10, height: 20)
            .opacity(visible ? 1 : 0)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 0.6).repeatForever()) {
                    visible = false
                }
            }
            .accessibilityHidden(true)
    }
}
