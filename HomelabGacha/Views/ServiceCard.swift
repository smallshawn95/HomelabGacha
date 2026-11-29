import SwiftUI
import UIKit

/// 抽出來的服務卡片。
struct ServiceCard: View {
    let service: HomelabService
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header

            Text(service.tagline)
                .font(.title3.bold())
                .foregroundStyle(.white)

            Text(service.description)
                .font(.callout)
                .foregroundStyle(Terminal.dim)
                .fixedSize(horizontal: false, vertical: true)

            Label("Port \(String(service.port))", systemImage: "point.3.connected.trianglepath.dotted")
                .font(Terminal.mono(.callout, weight: .semibold))
                .foregroundStyle(service.category.color)

            commandBlock

            Link(destination: service.githubURL) {
                Label("在 GitHub 查看", systemImage: "arrow.up.right.square")
                    .font(.callout.weight(.semibold))
            }
            .tint(service.category.color)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Terminal.panel, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(service.category.color.opacity(0.6), lineWidth: 1.5)
        )
        .shadow(color: service.category.color.opacity(0.25), radius: 16)
    }

    private var header: some View {
        HStack(spacing: 16) {
            logo
                .frame(width: 64, height: 64)

            VStack(alignment: .leading, spacing: 6) {
                Text(service.name)
                    .font(.title.bold())
                    .foregroundStyle(.white)
                Text(service.category.rawValue)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(service.category.color.opacity(0.2), in: Capsule())
                    .foregroundStyle(service.category.color)
            }
        }
    }

    @ViewBuilder
    private var logo: some View {
        if UIImage(named: service.logo) != nil {
            Image(service.logo)
                .resizable()
                .scaledToFit()
                .accessibilityLabel("\(service.name) Logo")
        } else {
            Image(systemName: service.category.symbol)
                .font(.system(size: 36))
                .foregroundStyle(service.category.color)
                .accessibilityHidden(true)
        }
    }

    private var commandBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("$ 部署指令")
                    .font(Terminal.mono(.caption, weight: .bold))
                    .foregroundStyle(Terminal.green)
                Spacer()
                Button {
                    UIPasteboard.general.string = service.dockerCommand
                    copied = true
                    Task {
                        try? await Task.sleep(for: .seconds(1.5))
                        copied = false
                    }
                } label: {
                    Label(copied ? "已複製" : "複製", systemImage: copied ? "checkmark" : "doc.on.doc")
                        .font(.caption.weight(.semibold))
                        .contentTransition(.symbolEffect(.replace))
                }
                .tint(Terminal.green)
                .sensoryFeedback(.success, trigger: copied) { _, new in new }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                Text(service.dockerCommand)
                    .font(Terminal.mono(.caption))
                    .foregroundStyle(.white.opacity(0.9))
                    .textSelection(.enabled)
                    .fixedSize()
            }
        }
        .padding(14)
        .background(Color.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    ServiceCard(service: ServiceData.services[0])
        .padding()
        .background(Terminal.background)
}
