import SwiftUI
import UIKit

/// 抽出來的服務卡片，外觀仿 Docker Desktop 的容器詳細資訊。
struct ServiceCard: View {
    let service: HomelabService
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(16)

            Divider().overlay(Theme.border)

            VStack(alignment: .leading, spacing: 14) {
                Text(service.tagline)
                    .font(.title3.bold())
                    .foregroundStyle(.white)

                Text(service.description)
                    .font(.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                infoRow(title: "Port(s)") {
                    Text("\(String(service.port)):\(String(service.port))")
                        .foregroundStyle(Theme.linkBlue)
                        .underline()
                }
                infoRow(title: "Image") {
                    Text(service.image)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                commandBlock

                Link(destination: service.githubURL) {
                    Label("在 GitHub 查看", systemImage: "arrow.up.right.square")
                        .font(.callout.weight(.semibold))
                }
                .tint(Theme.linkBlue)
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border))
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            logo
                .frame(width: 56, height: 56)
                .padding(6)
                .background(Theme.panelRaised, in: RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 8) {
                Text(service.name)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                HStack(spacing: 8) {
                    StatusBadge(text: "Running", color: Theme.running)
                    Text(service.category.rawValue)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(service.category.color.opacity(0.15), in: Capsule())
                        .foregroundStyle(service.category.color)
                }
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
                .font(.system(size: 32))
                .foregroundStyle(service.category.color)
                .accessibilityHidden(true)
        }
    }

    private func infoRow<Value: View>(title: String, @ViewBuilder value: () -> Value) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(Theme.secondary)
                .frame(width: 60, alignment: .leading)
            value()
                .font(Theme.mono(.footnote, weight: .medium))
        }
    }

    private var commandBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("部署指令")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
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
                .tint(Theme.linkBlue)
                .sensoryFeedback(.success, trigger: copied) { _, new in new }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                Text(service.dockerCommand)
                    .font(Theme.mono(.caption))
                    .foregroundStyle(.white.opacity(0.9))
                    .textSelection(.enabled)
                    .fixedSize()
            }
        }
        .padding(12)
        .background(Color.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.border))
    }
}

#Preview {
    ServiceCard(service: ServiceData.services[0])
        .padding()
        .background(Theme.background)
}
