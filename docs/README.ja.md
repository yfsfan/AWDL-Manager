# AWDL Manager for macOS

## v0.2.0 プレビュー

自動インターフェース検出、メニューバー、8言語、macOS 13以降向けユニバーサル PKG を追加。デーモンは起動時、メニューはログイン時に起動します。メニューの自動起動は個別に変更できます。モード変更には管理者認証が必要です。未署名・未公証で、旧版のアンインストールが必要です。`make pkg` で `build/dist/` に生成します。[最新版の説明](../README.md)を参照してください。以下は旧版 CLI の参考です。

**v0.1.0 実験的ソースプレビュー。** 実際の LAN 経路に基づいて AWDL を管理し、Wi-Fi の遅延やジッターを軽減します。

[English](../README.md) · [セキュリティ](../SECURITY.md) · [テスト](TESTING.md)

## 機能
auto は Wi-Fi 経路で AWDL を抑制し、指定した有線インターフェースで許可します。不明な経路には介入しません。block は再有効化を検出して無効化し、allow は許可、status は状態を表示します。ルーティングイベントと5秒の予備確認を使用します。macOS 自体の再有効化の試行は阻止できません。AirDrop などが影響を受けることがあります。

## インストール
macOS、Xcode Command Line Tools、管理者権限が必要です。ソースを確認し、一般ユーザーでビルドします。
```sh
make test
make
networksetup -listallhardwareports
route -n get 192.168.1.1
```
以下は例です。LAN の IPv4 アドレスと実際のインターフェース名に置き換えてください。有線がなければ - を指定します。
```sh
sudo /bin/bash install.sh 192.168.1.1 en0 en5,en6
```
SUID や SIP の変更、追加コードのダウンロードはありません。権限チェックに失敗してもシステムの権限を緩めないでください。

## 操作・アンインストール
```sh
CTL=/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl
"$CTL" status
sudo "$CTL" block
sudo "$CTL" allow
sudo "$CTL" auto
sudo /bin/bash uninstall.sh
```
更新時はアンインストール後に再ビルドしてください。メニューバー GUI は未実装です。実機動作、スリープ復帰、消費電力、有線切替は未検証です。不明な経路で AWDL が停止したままの場合は allow を使用してください。MIT ライセンス。
