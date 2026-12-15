# AWDL Manager for macOS

**v0.3.3 開発プレビュー** — 実際のネットワーク経路に基づき AWDL を管理し、Wi-Fi の遅延変動を軽減するツールです。

[English](../README.md) · [ダウンロード](https://github.com/yfsfan/AWDL-Manager/releases) · [セキュリティ](../SECURITY.md) · [テスト](TESTING.md)

<p align="center">
  <img src="awdl-manager-v0.3.2.webp" alt="AWDL Manager v0.3.2 実機画面：有線接続、AWDL 有効、サービス稼働中" width="320">
</p>

<p align="center"><sub>AWDL Manager v0.3.2 実機画面：有線接続、AWDL 有効、サービス稼働中</sub></p>

v0.3.2 は Apple Silicon Mac 1 台でインストールとアイコン非表示の初期実機確認を完了しました。残りの確認項目は[テスト記録](TESTING.md)を参照してください。

## 機能
- Automatic：Wi-Fi で AWDL を抑制し、有線では許可して切替時に一度復元を試みます。不明な経路は変更しません。Block は再有効化を検出して無効化、Allow は継続的に強制せず許可します。
- VPN がデフォルト経路を使用する場合、物理 IPv4 ゲートウェイが一意なら実際のインターフェースを確認します。不明・複数ゲートウェイでは推測しません。
- AW/DL アイコン（濃い表示 UP、薄い表示 DOWN、? は不明）、任意のモード表示、ネットワーク・AWDL・サービスの3列パネル。
- C デーモンは起動時、Swift/AppKit メニューはログイン時に起動（個別設定可）。経路イベント、250ms 最小間隔、5秒の予備確認。
- アクティブなコンソール管理者は毎回のパスワード入力が不要。同じユーザーのプロセスもこの限定権限を持ちます。GUI は root で実行しません。
- Apple Silicon/Intel 共通 PKG、アンインストーラ。外部ランタイム依存、テレメトリー、SUID、SIP 変更なし。

**メニューバーアイコンを非表示** にしてもサービス、モード、ログイン設定は変わらず、管理者認証は不要です。非表示の設定はログイン起動や上書き更新時に保持され、非表示中は表示の更新を停止します。「アプリケーション」または Spotlight から AWDL Manager を開くと再表示します。サービスを停止するには AWDL Manager を終了してください。

**Show Mode in Menu Bar** と **Start Menu at Login** は標準のチェック付きメニュー項目です。チェックは有効を示し、選択で切り替えます。後者はユーザーの launchd ログイン設定を読み取り、変更後に再確認します。システムサービスには影響せず、不明な状態では操作できません。追加のポーリングはなく、設定を保持します。画像は v0.3.2 のものです。v0.3.3 公開前は CI から入手してください。

## インストール・更新
ビルド対象 macOS 13 以降。実機確認は Apple Silicon Mac 1台のみ。Developer ID 署名・公証なし。ソースを確認し、Gatekeeper や SIP を無効化しないでください。

[Releases](https://github.com/yfsfan/AWDL-Manager/releases)または [CI](https://github.com/yfsfan/AWDL-Manager/actions) から PKG と SHA256SUMS.txt を取得し、`shasum -a 256 -c SHA256SUMS.txt` で完全性を確認します（発行者の認証ではありません）。`AWDL-Manager-0.3.3-preview.pkg` を開いて認証。新規は Automatic。正常な v0.2/v0.3 自動検出 PKG は上書き更新可能で、現ユーザーのメニューを停止・再起動し、モードとログイン設定を保持します。他のユーザーのメニューは終了してください。CLI・カスタム・不完全・停止設定のインストールは対象外。事前にバックアップし、メニューが現れなければ Applications から起動します。

## 利用・ビルド・削除
メニューを開き Option（⌥）キーを押すと、Open Project が Copy Diagnostics に切り替わります。

Copy Diagnostics は必要時に状態情報をコピーし、生ログ、ユーザー名、IP は含めません。AWDL Manager の終了時はデーモンを停止し、AWDL の復元を試みます。
Xcode Command Line Tools を用意し一般ユーザーで `make test`、`make pkg`（build/dist/）。CLI のみの導入、操作、復旧は[詳細](../README.md)を参照。
メニューをすべて終了し `AWDL-Manager-Uninstall-0.3.3-preview.pkg`（Install ボタンで削除）または確認済みソースの `sudo /bin/bash uninstall.sh` を実行。既知のファイルとサービスを削除し AWDL の復元を試みます。個人設定の完全削除は保証しません。


終了と停止後の再起動には管理者認証が必要な場合があります。通常のモード変更は従来どおりです。モードと自動起動設定は保持されます。失敗時はメニューを残し、Start Service で再試行できます。上書き更新前にサービスを起動してください。

## 制限
AirDrop、Sidecar、ピアツーピア AirPlay に影響する場合があります。macOS の有効化試行や遅延スパイクを完全には防げません。不明経路では以前の無効化を解除しません。通常更新、再起動、有線スリープ復帰、非管理者拒否、削除・再導入を初期確認済み。障害復旧、複数ユーザー、他の機種・OS、長期電力測定は未検証。安定版・監査済み製品ではありません。

MIT ライセンス。Apple とは無関係です。
