# AWDL Manager（macOS）

**v0.3.3 · 開發預覽版** — 依實際網路路由管理 AWDL，減少 Wi-Fi 延遲波動，有線連線時保留 Apple 接續互通功能。

[English](../README.md) · [下載](https://github.com/yfsfan/AWDL-Manager/releases) · [安全說明](../SECURITY.md) · [測試記錄](TESTING.md)

<p align="center">
  <img src="awdl-manager-v0.3.2.webp" alt="AWDL Manager v0.3.2 實機畫面：有線網路、AWDL 已啟用、服務執行中" width="320">
</p>

<p align="center"><sub>AWDL Manager v0.3.2 實機畫面：有線網路、AWDL 已啟用、服務執行中</sub></p>

v0.3.2 已在一台 Apple Silicon Mac 上完成初步安裝及圖示隱藏實測，剩餘驗證見[測試記錄](TESTING.md)。

## 功能
- Automatic：Wi-Fi 時抑制 AWDL，有線時允許並嘗試恢復一次，未知路由不干預。Block 在重新啟用時關閉；Allow 允許，不持續強制啟用。
- VPN 佔用預設路由時，嘗試以唯一實體 IPv4 閘道辨識介面；不同閘道或未知路由不猜測。
- AW/DL 原生選單列圖示（實色 UP、淡色 DOWN、問號未知），可顯示 auto/block/allow；三欄顯示網路、AWDL 與服務。
- C 背景服務隨開機啟動，Swift/AppKit 選單隨登入啟動，可獨立停用。路由事件、250ms 最小檢查間隔及五秒備援。
- 目前控制台管理員切換模式無須重複輸入密碼，同一使用者身分的程序亦有此有限權限。選單不以 root 執行。
- Apple Silicon/Intel 通用 PKG、獨立移除包；無第三方執行依賴、遙測、SUID 或 SIP 修改。

**隱藏選單列圖示** 只隱藏圖示，背景服務、管理模式與登入啟動設定不變，不需要管理員授權。偏好會隨登入啟動及覆蓋升級保留；隱藏時暫停選單狀態更新。從「應用程式」或 Spotlight 再次開啟 AWDL Manager 即可恢復圖示。若要停止服務，請選擇結束 AWDL Manager。

**Show Mode in Menu Bar** 與 **Start Menu at Login** 均採用原生勾選選單，勾選表示開啟，點選可切換。登入設定讀取並複核使用者的 launchd 登入設定，不控制背景系統服務；狀態無法確認時標記為未知並暫不可操作。不新增輪詢，保留原設定。截圖仍為 v0.3.2；v0.3.3 發佈前從 CI 取得。

## 安裝與升級
建置目標 macOS 13+；僅一台 Apple Silicon Mac 完成初步實測。安裝包未獲 Developer ID 簽署及公證，可能出現 Gatekeeper 提示。請審查原始碼，不要停用 Gatekeeper 或 SIP。

從 [Releases](https://github.com/yfsfan/AWDL-Manager/releases)或 [CI](https://github.com/yfsfan/AWDL-Manager/actions) 下載安裝、移除包與 SHA256SUMS.txt，以 `shasum -a 256 -c SHA256SUMS.txt` 驗證完整性（非身分證明）。執行 `AWDL-Manager-0.3.3-preview.pkg` 並授權。新安裝預設 Automatic；正常 v0.2/v0.3 自動辨識 PKG 可覆蓋升級，嘗試自動退出及恢復當前選單，保留模式與登入設定。其他使用者須先退出選單；CLI、自訂、殘缺或停用服務的安裝不支援直接升級。先備份；若選單未顯示，從 Applications 開啟。

## 使用、建置與移除
開啟選單並按住 Option（⌥）鍵，Open Project 即替換為 Copy Diagnostics。

Copy Diagnostics 按需複製版本、系統、介面、模式、AWDL 及服務狀態，不含原始日誌、使用者名稱或 IP。退出 AWDL Manager 會停止背景服務並嘗試恢復 AWDL。

安裝 Xcode Command Line Tools 後以一般使用者執行 `make test`、`make pkg`，輸出至 build/dist/。僅安裝背景服務可先執行 `make` 再執行 `sudo /bin/bash install.sh`。命令列與升級復原請參閱[完整說明](../README.md)。

退出所有選單，執行 `AWDL-Manager-Uninstall-0.3.3-preview.pkg`（Install 按鈕實際執行移除）或 `sudo /bin/bash uninstall.sh`，移除服務及已知檔案並嘗試恢復 AWDL UP；個人偏好不保證完全移除。


退出或重新開啟已停止的應用程式時可能需要管理員授權；模式切換仍無須重複授權。保留模式與自啟設定，重啟後服務依原設定啟動。失敗時保留介面；可選擇 Start Service 重試。覆蓋升級前先啟動服務。

## 限制
AWDL 抑制可能影響 AirDrop、Sidecar 及點對點 AirPlay，不能阻止系統嘗試啟用，也不保證零延遲尖峰。未知路由不主動恢復已關閉的 AWDL。一般升級、重啟、有線睡眠喚醒、非管理員拒絕及移除重裝已初步驗證；故障注入復原、其他硬體、完整多使用者授權及長期能耗尚待驗證。非穩定或經稽核版本。

MIT 授權；與 Apple 無關。
