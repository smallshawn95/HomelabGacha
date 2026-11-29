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
            VStack(alignment: .leading, spacing: 24) {
                header
                filter
                result
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .background(Terminal.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) { deployButton }
        .sensoryFeedback(.success, trigger: current?.id) { _, new in new != nil }
    }

    // MARK: - 區塊

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text("~/homelab $")
                    .foregroundStyle(Terminal.green)
                Text("今天架什麼？")
                    .foregroundStyle(.white)
                BlinkingCursor()
            }
            .font(Terminal.mono(.title2, weight: .bold))

            Text("按下 docker run，隨機抽一個自架服務")
                .font(.subheadline)
                .foregroundStyle(Terminal.dim)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var filter: some View {
        HStack {
            Text("分類")
                .font(Terminal.mono(.callout, weight: .semibold))
                .foregroundStyle(Terminal.dim)

            Picker("分類", selection: $selectedCategory) {
                Text("全部").tag(ServiceCategory?.none)
                ForEach(ServiceCategory.allCases) { category in
                    Label(category.rawValue, systemImage: category.symbol)
                        .tag(Optional(category))
                }
            }
            .pickerStyle(.menu)
            .tint(selectedCategory?.color ?? Terminal.green)
            .disabled(isDeploying)

            Spacer()

            Text("共 \(pool.count) 個服務")
                .font(Terminal.mono(.caption))
                .foregroundStyle(Terminal.dim)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Terminal.panel, in: RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
    private var result: some View {
        if isDeploying && !logLines.isEmpty {
            TerminalLogView(lines: logLines)
                .transition(.opacity)
        } else if let current {
            ServiceCard(service: current)
                .id(current.id)
                .transition(.scale(scale: 0.85).combined(with: .opacity))
        } else {
            placeholder
                .transition(.opacity)
        }
    }

    private var placeholder: some View {
        VStack(spacing: 16) {
            Image(systemName: "shippingbox.fill")
                .font(.system(size: 56))
                .foregroundStyle(Terminal.green)
            Text("還沒有部署任何服務")
                .font(.headline)
                .foregroundStyle(.white)
            Text("按下方的 docker run 抽出今天要架的服務")
                .font(.callout)
                .foregroundStyle(Terminal.dim)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .background(Terminal.panel, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Terminal.border, style: StrokeStyle(lineWidth: 1.5, dash: [6]))
        )
    }

    private var deployButton: some View {
        Button(action: deploy) {
            HStack(spacing: 10) {
                Image(systemName: isDeploying ? "hourglass" : "dice.fill")
                    .contentTransition(.symbolEffect(.replace))
                Text(isDeploying ? "部署中..." : "docker run")
                    .font(Terminal.mono(.headline, weight: .bold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundStyle(.black)
            .background(Terminal.green.opacity(isDeploying ? 0.5 : 1), in: RoundedRectangle(cornerRadius: 16))
        }
        .disabled(isDeploying || pool.isEmpty)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Terminal.background.opacity(0.95))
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
