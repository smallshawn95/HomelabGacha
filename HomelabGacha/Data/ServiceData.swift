import Foundation

/// 扭蛋機裡的所有服務。docker 指令參考各專案官方文件（2026-11）。
enum ServiceData {
    static let services: [HomelabService] = [
        HomelabService(
            name: "Navidrome",
            logo: "navidrome",
            category: .media,
            tagline: "打造你自己的 Spotify",
            description: "把硬碟裡的音樂變成串流服務，支援 Subsonic API，手機用任何 Subsonic 客戶端都能隨時聽。",
            port: 4533,
            dockerCommand: #"""
            docker run -d \
              --name navidrome \
              --restart=unless-stopped \
              --user $(id -u):$(id -g) \
              -v /path/to/music:/music \
              -v /path/to/data:/data \
              -p 4533:4533 \
              -e ND_LOGLEVEL=info \
              navidrome/navidrome:latest
            """#,
            githubURL: URL(string: "https://github.com/navidrome/navidrome")!
        ),
        HomelabService(
            name: "Uptime Kuma",
            logo: "uptime-kuma",
            category: .monitor,
            tagline: "服務掛掉馬上通知你",
            description: "監控網站、API、TCP、DNS 等服務是否在線，可以透過 Discord、Telegram 等 90 多種管道發送通知。",
            port: 3001,
            dockerCommand: #"""
            docker run -d \
              --restart=always \
              -p 3001:3001 \
              -v uptime-kuma:/app/data \
              --name uptime-kuma \
              louislam/uptime-kuma:2
            """#,
            githubURL: URL(string: "https://github.com/louislam/uptime-kuma")!
        ),
        HomelabService(
            name: "Beszel",
            logo: "beszel",
            category: .monitor,
            tagline: "輕量的伺服器資源監控",
            description: "用圖表記錄每台主機的 CPU、記憶體、硬碟與 Docker 容器用量，資源超標時會發出警報。",
            port: 8090,
            dockerCommand: #"""
            docker run -d \
              --name beszel \
              --restart=unless-stopped \
              --volume beszel_data:/beszel_data \
              -e APP_URL=http://localhost:8090 \
              -p 8090:8090 \
              henrygd/beszel
            """#,
            githubURL: URL(string: "https://github.com/henrygd/beszel")!
        ),
        HomelabService(
            name: "Memos",
            logo: "memos",
            category: .productivity,
            tagline: "自架的碎片筆記時間軸",
            description: "像發推文一樣快速記下想法，支援 Markdown 和標籤，資料完全保存在自己的主機上。",
            port: 5230,
            dockerCommand: #"""
            docker run -d \
              --name memos \
              -p 5230:5230 \
              -v ~/.memos:/var/opt/memos \
              neosmemo/memos:stable
            """#,
            githubURL: URL(string: "https://github.com/usememos/memos")!
        ),
        HomelabService(
            name: "Homepage",
            logo: "homepage",
            category: .dashboard,
            tagline: "把所有服務集中在一個首頁",
            description: "高度可自訂的起始頁，可以串接 Docker 與上百種服務的 API，即時顯示每個服務的狀態。",
            port: 3000,
            dockerCommand: #"""
            docker run -d \
              --name homepage \
              -e HOMEPAGE_ALLOWED_HOSTS=localhost:3000 \
              -e PUID=1000 \
              -e PGID=1000 \
              -p 3000:3000 \
              -v /path/to/config:/app/config \
              -v /var/run/docker.sock:/var/run/docker.sock:ro \
              --restart unless-stopped \
              ghcr.io/gethomepage/homepage:latest
            """#,
            githubURL: URL(string: "https://github.com/gethomepage/homepage")!
        ),
        HomelabService(
            name: "Cobalt",
            logo: "cobalt",
            category: .tool,
            tagline: "乾淨無廣告的影片下載器",
            description: "貼上網址就能下載 YouTube、Instagram、TikTok 等平台的影片或音訊，沒有廣告也沒有追蹤。",
            port: 9000,
            dockerCommand: #"""
            docker run -d \
              --name cobalt \
              --init \
              --read-only \
              --restart unless-stopped \
              -p 9000:9000/tcp \
              -e API_URL="https://api.url.example/" \
              ghcr.io/imputnet/cobalt:11
            """#,
            githubURL: URL(string: "https://github.com/imputnet/cobalt")!
        ),
        HomelabService(
            name: "Wakapi",
            logo: "wakapi",
            category: .productivity,
            tagline: "自架的 WakaTime，記錄寫程式時間",
            description: "搭配 WakaTime 編輯器外掛，統計你每天在哪些專案、語言上寫了多久程式，還能產生 README 徽章。",
            port: 3000,
            dockerCommand: #"""
            SALT="$(cat /dev/urandom | LC_ALL=C tr -dc 'a-zA-Z0-9' | fold -w ${1:-32} | head -n 1)"
            docker run -d \
              --init \
              -p 3000:3000 \
              -e "WAKAPI_PASSWORD_SALT=$SALT" \
              -v wakapi-data:/data \
              --name wakapi \
              --restart unless-stopped \
              ghcr.io/muety/wakapi:latest
            """#,
            githubURL: URL(string: "https://github.com/muety/wakapi")!
        ),
        HomelabService(
            name: "Vaultwarden",
            logo: "vaultwarden",
            category: .security,
            tagline: "自架的 Bitwarden 密碼庫",
            description: "用 Rust 重寫的輕量 Bitwarden 伺服器，可以直接使用官方 Bitwarden App 與瀏覽器擴充功能。",
            port: 8000,
            dockerCommand: #"""
            docker run --detach --name vaultwarden \
              --env DOMAIN="https://vw.domain.tld" \
              --volume /vw-data/:/data/ \
              --restart unless-stopped \
              --publish 127.0.0.1:8000:80 \
              vaultwarden/server:latest
            """#,
            githubURL: URL(string: "https://github.com/dani-garcia/vaultwarden")!
        ),
        HomelabService(
            name: "Jellyfin",
            logo: "jellyfin",
            category: .media,
            tagline: "完全免費的自架影音串流平台",
            description: "整理電影、影集與音樂，自動抓取海報和簡介，電視、手機、瀏覽器都能觀看，沒有任何付費功能。",
            port: 8096,
            dockerCommand: #"""
            docker run -d \
              --name jellyfin \
              --user 1000:1000 \
              -p 8096:8096/tcp \
              -p 7359:7359/udp \
              --volume jellyfin-config:/config \
              --volume jellyfin-cache:/cache \
              --mount type=bind,source=/path/to/media,target=/media \
              --restart=unless-stopped \
              jellyfin/jellyfin
            """#,
            githubURL: URL(string: "https://github.com/jellyfin/jellyfin")!
        ),
        HomelabService(
            name: "AdGuard Home",
            logo: "adguard-home",
            category: .network,
            tagline: "全家網路一起擋廣告",
            description: "架成區網的 DNS 伺服器，所有連上的裝置都能擋掉廣告與追蹤器，port 3000 是首次設定的精靈頁面。",
            port: 3000,
            dockerCommand: #"""
            docker run --name adguardhome \
              --restart unless-stopped \
              -v /my/own/workdir:/opt/adguardhome/work \
              -v /my/own/confdir:/opt/adguardhome/conf \
              -p 53:53/tcp -p 53:53/udp \
              -p 80:80/tcp -p 3000:3000/tcp \
              -d adguard/adguardhome
            """#,
            githubURL: URL(string: "https://github.com/AdguardTeam/AdGuardHome")!
        ),
    ]
}
