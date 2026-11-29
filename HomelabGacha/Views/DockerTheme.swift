import SwiftUI

/// 仿 Docker Desktop 深色主題的共用配色與字體。
enum Theme {
    static let background = Color(red: 0.094, green: 0.102, blue: 0.122)   // #181A1F
    static let panel = Color(red: 0.133, green: 0.145, blue: 0.169)        // #22252B
    static let panelRaised = Color(red: 0.161, green: 0.176, blue: 0.204)  // #292D34
    static let border = Color(red: 0.192, green: 0.208, blue: 0.239)       // #31353D
    static let dockerBlue = Color(red: 0.114, green: 0.388, blue: 0.929)   // #1D63ED
    static let linkBlue = Color(red: 0.400, green: 0.616, blue: 0.996)     // #669DFE
    static let running = Color(red: 0.204, green: 0.761, blue: 0.478)      // #34C27A
    static let secondary = Color(red: 0.663, green: 0.686, blue: 0.737)    // #A9AFBC

    static func mono(_ style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .monospaced).weight(weight)
    }
}

/// Docker 鯨魚圖示（template，可以套用任何顏色）。
struct DockerIcon: View {
    var size: CGFloat = 24

    var body: some View {
        Image("docker")
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Docker Desktop 風格的狀態燈號（● Running）。
struct StatusBadge: View {
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(text)
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(color.opacity(0.15), in: Capsule())
    }
}

/// 閃爍的終端機游標，用在標題與部署 log。
struct BlinkingCursor: View {
    var color: Color = Theme.secondary
    var height: CGFloat = 16

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = true

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: height / 2, height: height)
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
