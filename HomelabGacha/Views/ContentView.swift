import SwiftUI

struct ContentView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// nil 代表「全部」
    @State private var selectedCategory: ServiceCategory?
    @State private var current: HomelabService?
    @State private var isDeploying = false
    @State private var logLines: [LogLine] = []

    private var pool: [HomelabService] {
        guard let selectedCategory else { return ServiceData.services }
        return ServiceData.services.filter { $0.category == selectedCategory }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                filter
                result
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) { deployButton }
        .sensoryFeedback(.success, trigger: current?.id) { _, new in new != nil }
    }

    // MARK: - 區塊

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text("~/homelab $")
                    .foregroundStyle(Theme.running)
                Text("今天架什麼？")
                    .foregroundStyle(.white)
                BlinkingCursor(color: Theme.running, height: 20)
            }
            .font(Theme.mono(.title2, weight: .bold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)

            Text("Containers · 隨機部署一個自架服務")
                .font(.subheadline)
                .foregroundStyle(Theme.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var filter: some View {
        HStack(spacing: 10) {
            Image(systemName: "line.3.horizontal.decrease")
                .foregroundStyle(Theme.secondary)

            Picker("分類", selection: $selectedCategory) {
                Text("全部分類").tag(ServiceCategory?.none)
                ForEach(ServiceCategory.allCases) { category in
                    Label(category.rawValue, systemImage: category.symbol)
                        .tag(Optional(category))
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .disabled(isDeploying)

            Spacer()

            Text("\(pool.count) images")
                .font(.footnote)
                .foregroundStyle(Theme.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border))
    }

    @ViewBuilder
    private var result: some View {
        if isDeploying && !logLines.isEmpty {
            TerminalLogView(lines: logLines)
                .transition(.opacity)
        } else if let current {
            ServiceCard(service: current)
                .id(current.id)
                .transition(.scale(scale: 0.9).combined(with: .opacity))
        } else {
            placeholder
                .transition(.opacity)
        }
    }

    private var placeholder: some View {
        VStack(spacing: 14) {
            DockerIcon(size: 64)
                .foregroundStyle(Theme.secondary.opacity(0.6))
            Text("還沒有執行中的容器")
                .font(.headline)
                .foregroundStyle(.white)
            Text("按下方的 docker run，抽出今天要架的服務")
                .font(.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border))
    }

    private var deployButton: some View {
        Button(action: deploy) {
            HStack(spacing: 10) {
                if isDeploying {
                    ProgressView()
                        .tint(.white)
                } else {
                    DockerIcon(size: 24)
                }
                Text(isDeploying ? "部署中..." : "docker run")
                    .font(Theme.mono(.headline, weight: .bold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundStyle(.white)
            .background(Theme.dockerBlue.opacity(isDeploying ? 0.6 : 1), in: RoundedRectangle(cornerRadius: 12))
        }
        .disabled(isDeploying || pool.isEmpty)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Theme.background.opacity(0.95))
        .accessibilityLabel("隨機抽一個服務")
    }

    // MARK: - 隨機抽卡

    private func deploy() {
        // 避開上一次抽到的服務；篩選後只剩一個時就直接抽它
        let candidates = pool.count > 1 ? pool.filter { $0.id != current?.id } : pool
        guard let next = candidates.randomElement() else { return }

        isDeploying = true

        Task {
            if !reduceMotion {
                withAnimation(.easeOut(duration: 0.2)) {
                    logLines = [LogLine(text: "$ docker pull \(next.image)")]
                }
                let steps = [
                    LogLine(text: "Pulling image..."),
                    LogLine(text: "Creating container \(next.name.lowercased())..."),
                    LogLine(text: "✓ Container started on port \(String(next.port))", isSuccess: true),
                ]
                for step in steps {
                    try? await Task.sleep(for: .milliseconds(280))
                    withAnimation(.easeOut(duration: 0.2)) {
                        logLines.append(step)
                    }
                }
                try? await Task.sleep(for: .milliseconds(350))
            }

            withAnimation(.spring(duration: 0.5, bounce: 0.3)) {
                current = next
                isDeploying = false
                logLines = []
            }
        }
    }
}

#Preview {
    ContentView()
}
