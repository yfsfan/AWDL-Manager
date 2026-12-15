# AWDL Manager（macOS）

**v0.3.3 · 开发预览版** — 根据实际网络路由管理 Apple Wireless Direct Link（AWDL），减少 Wi-Fi 延迟波动，有线连接时保留 Apple 连续互通功能。

[English](../README.md) · [下载](https://github.com/yfsfan/AWDL-Manager/releases) · [安全说明](../SECURITY.md) · [测试记录](TESTING.md)

<p align="center">
  <img src="awdl-manager-v0.3.2.webp" alt="AWDL Manager v0.3.2 实机运行截图：有线网络、AWDL 已启用、服务运行中" width="320">
</p>

<p align="center"><sub>AWDL Manager v0.3.2 实机运行截图：有线网络、AWDL 已启用、服务运行中</sub></p>

v0.3.2 已在一台 Apple Silicon Mac 上完成初步安装及图标隐藏实测，剩余验证见[测试记录](TESTING.md)。

## 功能
- Automatic：Wi-Fi 时抑制 AWDL，有线时允许并在进入策略时尝试恢复一次；未知路由不干预。Block 在重新开启时关闭；Allow 允许，不持续强制开启。
- VPN 占用默认路由时，尝试通过唯一物理 IPv4 网关识别实际接口；不同网关或未知路由不猜测。
- 原生 AW/DL 菜单栏图标（实色 UP、淡色 DOWN、问号未知），可显示 auto/block/allow；顶部三列展示网络、AWDL、服务状态。
- C 后台服务随系统启动，Swift/AppKit 菜单随登录启动，可独立关闭。路由事件驱动、250ms 最小检查间隔、5 秒兜底检查。
- 当前控制台管理员切换模式无需重复输入密码；同一用户身份的其他本地进程也具有此有限权限。菜单不以 root 运行。
- Apple Silicon / Intel 通用 PKG、独立卸载包；无第三方运行依赖、遥测、SUID 或 SIP 修改。

**隐藏菜单栏图标（Hide Menu Bar Icon）** 只隐藏图标，后台仍按原模式运行，不改变登录启动设置，无需管理员授权。隐藏偏好随登录启动和覆盖升级保留；隐藏期间暂停菜单状态刷新。再次从“应用程序”或 Spotlight 打开 AWDL Manager 即可恢复图标。若要停止后台服务，请使用“退出 AWDL Manager”。

**Show Mode in Menu Bar（在菜单栏显示模式）**与 **Start Menu at Login（登录时启动菜单）**均采用原生勾选菜单，打勾表示开启，点击可切换。登录设置读取并复核当前用户的 launchd 登录设置，不控制后台系统服务；无法确认时标记为未知并暂不可操作。不新增轮询，保留原设置。截图仍为 v0.3.2；v0.3.3 发布前从 CI 获取。

## 安装及升级
构建目标 macOS 13+，仅一台 Apple Silicon Mac 完成初步实测。安装包未获 Developer ID 签名及苹果公证，可能触发 Gatekeeper 提示。请审查源码，不要关闭 Gatekeeper 或 SIP。

从 [GitHub Releases](https://github.com/yfsfan/AWDL-Manager/releases)或 [CI](https://github.com/yfsfan/AWDL-Manager/actions) 下载安装包、卸载包和 SHA256SUMS.txt。在下载目录运行 `shasum -a 256 -c SHA256SUMS.txt` 校验完整性，但这不能证明开发者身份。

双击 `AWDL-Manager-0.3.3-preview.pkg` 并授权。新安装默认 Automatic。健康的 v0.2/v0.3 自动识别 PKG 可覆盖升级，尝试自动退出并恢复当前用户菜单，保留模式和登录设置。其他用户运行菜单时请先退出对应会话；CLI、自定义、残缺或停用服务的安装不支持直接覆盖。升级前备份。若菜单未出现，可从 Applications 打开。

## 使用与诊断
打开菜单并按住 Option（⌥）键，Open Project 即替换为 Copy Diagnostics。

菜单可切换模式、显示模式文字、控制登录启动、复制诊断、退出 AWDL Manager（停止后台服务并尝试恢复 AWDL）。Copy Diagnostics 仅按需复制版本、系统、接口、模式、AWDL 及服务状态等信息，不包含原始日志、用户名或 IP 地址。


点击退出或重新打开已停止的应用时，macOS 可能要求管理员授权；平常切换模式仍免重复授权。退出保留管理模式及自启动设置，重启后后台仍按原配置启动。退出失败时保留界面并提示；如需重试启动，选择 Start Service。覆盖升级前须先启动服务。

## 源码构建与卸载
安装 Xcode Command Line Tools 后以普通用户执行 `make test` 和 `make pkg`，输出在 build/dist/。只安装后台可执行 `make` 后运行 `sudo /bin/bash install.sh`。具体源码构建、命令行控制、自定义路由及升级恢复见[英文完整说明](../README.md)。

退出菜单及其他用户会话中的菜单，运行 `AWDL-Manager-Uninstall-0.3.3-preview.pkg`（按钮虽显示 Install，实际执行卸载），或从已审查的源码运行 `sudo /bin/bash uninstall.sh`。卸载停止服务、移除安装文件并尝试恢复 AWDL 为 UP；个人偏好不保证全部清除。

## 已知限制
抑制 AWDL 可能影响 AirDrop、随航和点对点 AirPlay；无法阻止 macOS 尝试开启 AWDL，也不保证零延迟尖峰。未知路由不会主动恢复此前关闭的 AWDL。正常升级、重启、有线睡眠唤醒、非管理员请求拒绝、卸载及重新安装已初步验证；故障注入恢复、更多硬件及系统、多用户授权、长期能耗仍待验证。不是稳定或经审计的发行版。

MIT 许可证；与 Apple 无关联。
