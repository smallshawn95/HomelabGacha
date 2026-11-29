import SwiftUI

/// 自架服務的分類，決定標籤顏色與缺圖時的備用圖示。
enum ServiceCategory: String, CaseIterable, Identifiable {
    case media = "影音媒體"
    case monitor = "監控"
    case productivity = "生產力"
    case security = "安全"
    case network = "網路"
    case dashboard = "儀表板"
    case tool = "工具"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .media: .pink
        case .monitor: .green
        case .productivity: .yellow
        case .security: .red
        case .network: .cyan
        case .dashboard: .purple
        case .tool: .orange
        }
    }

    var symbol: String {
        switch self {
        case .media: "play.rectangle.fill"
        case .monitor: "waveform.path.ecg"
        case .productivity: "note.text"
        case .security: "lock.shield.fill"
        case .network: "network"
        case .dashboard: "square.grid.2x2.fill"
        case .tool: "wrench.and.screwdriver.fill"
        }
    }
}

/// 一個可以用 Docker 架起來的自架服務。
struct HomelabService: Identifiable {
    let id = UUID()
    /// 服務名稱
    let name: String
    /// Assets.xcassets 裡的 Logo 名稱
    let logo: String
    let category: ServiceCategory
    /// 一句話介紹
    let tagline: String
    /// 能幫你做什麼
    let description: String
    /// 預設 Web 介面 port
    let port: Int
    /// 官方文件提供的 docker run 指令
    let dockerCommand: String
    let githubURL: URL

    /// 從指令最後一行取出 image 名稱，給部署動畫使用。
    var image: String {
        dockerCommand
            .split(separator: "\n")
            .last
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .map { $0.hasPrefix("-d ") ? String($0.dropFirst(3)) : $0 } ?? name
    }
}
