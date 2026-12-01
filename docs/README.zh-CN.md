# AWDL Manager（macOS）

## v0.2.0 预览版新增功能

新增自动网卡识别、原生菜单栏、八种语言界面及通用 PKG 构建（macOS 13+，Apple Silicon / Intel）。后台随系统开机启动，菜单随登录启动，可单独关闭菜单自启。菜单切换管理模式需要管理员授权。当前预览包未签名、未公证，需先卸载旧版，不支持覆盖升级。运行 `make pkg` 可在 `build/dist/` 构建安装包、卸载包和 SHA256 校验文件。自动识别对 VPN、未知网卡及无 IPv4 网关的情况不干预。请先查看[新版完整说明](../README.md)和[测试计划](TESTING.md)。下方内容为 v0.1 命令行兼容安装参考；新版无参数 `sudo /bin/bash install.sh` 也可启用自动识别（仅后台）。

**v0.1.0 实验性源码预览版。** 根据 Mac 实际使用的局域网路由自动管理 AWDL，减少 Wi-Fi 远程桌面和串流的延迟波动，有线连接时保留苹果连续互通功能。

[English](../README.md) · [安全说明](../SECURITY.md) · [测试计划](TESTING.md)

## 功能
- auto：指定目标经过 Wi-Fi 时压制 AWDL；经过明确配置的有线接口时允许并尝试恢复一次；未知接口不干预。
- block：检测 AWDL 自动开启后再次关闭。
- allow：允许 AWDL，在切换时尝试恢复一次，不持续强制开启。
- status：查看模式、服务注册状态及接口标志。

采用路由事件监听、250ms 最小检查间隔及 5 秒兜底检查；不会把未知 VPN 接口当成有线。无法阻止 macOS 尝试开启 AWDL，只能在开启后再次关闭。禁用可能影响 AirDrop、随航等功能。

## 安装
需要 macOS、Xcode Command Line Tools 和管理员权限。先审查源码，以普通用户构建：
```sh
make test
make
networksetup -listallhardwareports
route -n get 192.168.1.1
```
以下仅为示例，替换成自己的局域网目标 IPv4、Wi-Fi 接口、有线接口列表；没有有线接口时用 -。插拔网线分别核实实际路由。
```sh
sudo /bin/bash install.sh 192.168.1.1 en0 en5,en6
```
安装器不下载其他代码，使用 root 所有的 LaunchDaemon，不使用 SUID、不关闭 SIP。若安装器拒绝目录权限，不要放宽系统权限。

## 操作
```sh
CTL=/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl
"$CTL" status
sudo "$CTL" block
sudo "$CTL" allow
sudo "$CTL" auto
```
原有 ifconfig 快捷命令不会修改守护进程模式；需要 AirDrop 时先切换 allow。卸载：
```sh
sudo /bin/bash uninstall.sh
```
更新时先卸载，再重新构建安装。

## 注意
目前是命令行预览版，无菜单栏 GUI。macOS 原生运行、睡眠唤醒、雷电切换、功耗及 root 安装仍需实机测试。未知路由不会强制恢复之前关闭的 AWDL，必要时手动 allow。路由查询不代表目标可达。不要通过 curl | bash 安装未经审查的代码。MIT 许可证。
