# AWDL Manager（macOS）
**v0.1.0 實驗性原始碼預覽版。** 依據實際區域網路路由管理 AWDL，降低 Wi-Fi 遠端桌面的延遲抖動，有線連線時保留 Apple 接續互通功能。

[English](../README.md) · [安全說明](../SECURITY.md) · [測試計畫](TESTING.md)

## 功能
auto：Wi-Fi 時抑制 AWDL，指定有線介面時允許並嘗試恢復一次；未知介面不干預。block：偵測重新啟用後關閉。allow：允許 AWDL。status：顯示狀態。
程式使用路由事件及五秒備援檢查。不能阻止 macOS 嘗試啟用 AWDL；停用可能影響 AirDrop、Sidecar 等功能。

## 安裝
需要 macOS、Xcode Command Line Tools 與管理員權限。先檢查原始碼，以一般使用者編譯：
```sh
make test
make
networksetup -listallhardwareports
route -n get 192.168.1.1
```
以下為範例，請替換目標 IPv4、Wi-Fi 及有線介面（沒有有線介面用 -）：
```sh
sudo /bin/bash install.sh 192.168.1.1 en0 en5,en6
```
不使用 SUID，不修改 SIP，不下載額外程式碼。若權限檢查失敗，請勿放寬系統目錄權限。

## 控制及移除
```sh
CTL=/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl
"$CTL" status
sudo "$CTL" block
sudo "$CTL" allow
sudo "$CTL" auto
sudo /bin/bash uninstall.sh
```
更新請先移除，再重新編譯安裝。此版本沒有選單列介面；實機、睡眠喚醒、功耗及有線切換尚待驗證。未知路由不會自動恢復已關閉的 AWDL，必要時使用 allow。MIT 授權。
