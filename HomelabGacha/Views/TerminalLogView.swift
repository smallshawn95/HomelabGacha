import SwiftUI

/// 一行部署 log。
struct LogLine: Identifiable {
    let id = UUID()
    let text: String
    var isSuccess = false
}

/// 抽卡時顯示的假部署過程，外觀仿 Docker Desktop 的 Logs 分頁。
struct TerminalLogView: View {
    let lines: [LogLine]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                ProgressView()
                    .controlSize(.small)
                    .tint(Theme.dockerBlue)
                Text("Logs")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Spacer()
                StatusBadge(text: "Starting", color: .orange)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider().overlay(Theme.border)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(lines) { line in
                    Text(line.text)
                        .font(Theme.mono(.footnote))
                        .foregroundStyle(line.isSuccess ? Theme.running : Theme.secondary)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
                if lines.last?.isSuccess != true {
                    BlinkingCursor()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color.black.opacity(0.35))
        }
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: 12))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border))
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
    .background(Theme.background)
}
