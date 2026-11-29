import SwiftUI

/// 一行部署 log。
struct LogLine: Identifiable {
    let id = UUID()
    let text: String
    var isSuccess = false
}

/// 抽卡時顯示的假部署過程。
struct TerminalLogView: View {
    let lines: [LogLine]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(lines) { line in
                Text(line.text)
                    .font(Terminal.mono(.callout))
                    .foregroundStyle(line.isSuccess ? Terminal.green : Terminal.dim)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
            if lines.last?.isSuccess != true {
                BlinkingCursor()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Terminal.panel, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Terminal.border))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("正在部署")
    }
}

#Preview {
    TerminalLogView(lines: [
        LogLine(text: "$ docker pull navidrome/navidrome:latest"),
        LogLine(text: "Pulling image..."),
        LogLine(text: "✓ Container started", isSuccess: true),
    ])
    .padding()
    .background(Terminal.background)
}
