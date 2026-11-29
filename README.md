# 🎲 HomelabGacha｜今天架什麼？

**HomelabGacha** 是以 **SwiftUI** 開發的 Homelab 自架服務扭蛋機。按下「**docker run**」後，App 會跑一段終端機風格的部署動畫，再隨機抽出一個自架服務，附上 Logo、介紹、預設 port 和官方 `docker run` 指令。

> 本專案為**彼得潘 #226 隨機 App 加分作業**，服務資料內建於程式中，不需要網路或後端。

## ✨ 主要功能

### 🎰 隨機抽服務
- 按下「**docker run**」後從清單中用 `randomElement()` 隨機抽一個服務。
- 連續抽卡時會**避開上一次抽到的服務**；篩選後只剩一個服務時直接抽出該服務。
- 抽卡過程顯示假的部署 log：`docker pull`、`Pulling image...`、`Creating container...`、`✓ Container started`。
- 抽出新服務時有卡片縮放動畫和觸覺回饋；開啟系統「減少動態效果」時會略過部署動畫。

### 🗂️ 分類篩選
- 以 `Picker` 選擇「全部」或 7 種分類：影音媒體、監控、生產力、安全、網路、儀表板、工具。
- 每個分類有專屬顏色，套用在分類標籤、卡片外框與光暈上。

### 📇 服務卡片
- 顯示 **Logo、名稱、分類、一句話介紹、詳細說明、預設 port、docker 指令與 GitHub 連結**。
- docker 指令使用等寬字體，可以左右捲動、長按選取，或按「**複製**」直接複製到剪貼簿。
- 「在 GitHub 查看」使用 `Link` 開啟專案頁面。

## 📦 收錄服務

| 服務 | 分類 | Port | 一句話介紹 |
| --- | --- | --- | --- |
| Navidrome | 影音媒體 | 4533 | 打造你自己的 Spotify |
| Uptime Kuma | 監控 | 3001 | 服務掛掉馬上通知你 |
| Beszel | 監控 | 8090 | 輕量的伺服器資源監控 |
| Memos | 生產力 | 5230 | 自架的碎片筆記時間軸 |
| Homepage | 儀表板 | 3000 | 把所有服務集中在一個首頁 |
| Cobalt | 工具 | 9000 | 乾淨無廣告的影片下載器 |
| Wakapi | 生產力 | 3000 | 自架的 WakaTime，記錄寫程式時間 |
| Vaultwarden | 安全 | 8000 | 自架的 Bitwarden 密碼庫 |
| Jellyfin | 影音媒體 | 8096 | 完全免費的自架影音串流平台 |
| AdGuard Home | 網路 | 3000 | 全家網路一起擋廣告 |

docker 指令參考各專案的官方 README 或文件（2026 年 11 月）；Cobalt 官方只提供 docker compose 範例，App 內的指令是依該範例改寫成 `docker run`。完整資料以 `ServiceData.swift` 為準。

## 🧱 資料型別

```swift
struct HomelabService: Identifiable {
    let id = UUID()
    let name: String           // 服務名稱
    let logo: String           // Assets 圖片名稱
    let category: ServiceCategory
    let tagline: String        // 一句話介紹
    let description: String    // 詳細說明
    let port: Int              // 預設 port
    let dockerCommand: String  // docker run 指令
    let githubURL: URL
}
```

## 🧰 開發技術

| 項目 | 技術 |
| --- | --- |
| 語言 | Swift |
| 介面 | SwiftUI |
| 資料 | 自訂 `struct HomelabService`、`enum ServiceCategory`，10 筆資料存於 Array |
| 狀態與動畫 | `@State`、`withAnimation`、`transition`、`contentTransition`、Swift Concurrency（`Task.sleep`） |
| 互動 | `Picker`、`Button`、`Link`、`.textSelection`、`UIPasteboard`、`.sensoryFeedback` |
| 最低版本 | iOS 18.0 |

## 📁 專案結構

```
HomelabGacha/
├── HomelabGachaApp.swift
├── Models/HomelabService.swift   // 資料型別與分類
├── Data/ServiceData.swift        // 10 個服務的資料
├── Views/ContentView.swift       // 主畫面、篩選、隨機抽卡
├── Views/ServiceCard.swift       // 服務卡片
├── Views/TerminalLogView.swift   // 部署動畫
├── Views/DockerTheme.swift       // Docker Desktop 配色、狀態燈號與鯨魚圖示
└── Assets.xcassets               // 服務 Logo
```

## ▶️ 執行方式

1. 使用 Xcode 16 以上版本開啟 `HomelabGacha.xcodeproj`。
2. 選擇 iPhone 模擬器後按下 Run（⌘R）。

## 🙏 圖片來源

服務 Logo 取自 [homarr-labs/dashboard-icons](https://github.com/homarr-labs/dashboard-icons)，各 Logo 的商標權屬於對應的專案，本作品僅作課程練習使用。

Docker 鯨魚圖示取自 [Simple Icons](https://simpleicons.org/)（CC0），Docker 商標屬於 Docker, Inc.；介面配色參考 Docker Desktop 深色主題。
