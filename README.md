# NExT Disable Admin Bar Hover

[![Try in WordPress Playground](https://img.shields.io/badge/Try%20in-WordPress%20Playground-3858e9?logo=wordpress)](https://playground.wordpress.net/?blueprint-url=https://raw.githubusercontent.com/AtsushiA/NExT-Disable-Admin-Bar-My-Account-Hover/main/blueprint.json)

WordPressのアドミンバーのトップセカンダリメニュー（`#wp-admin-bar-top-secondary`）のマウスオーバー機能を無効化するプラグインです。

## 概要

このプラグインは、WordPressのアドミンバーの右側にあるメニュー項目にマウスオーバーしたときに表示されるドロップダウンメニューを無効化します。これにより、誤ってメニューを開いてしまうことを防ぎ、よりシンプルなユーザー体験を提供します。

## 機能

- **マウスオーバー時のサブメニュー非表示**: メニュー項目にカーソルを合わせてもサブメニューが表示されません
- **ホバー効果の無効化**: マウスオーバー時の背景色変更などの視覚効果を無効化
- **リンクのクリックは有効**: メニュー項目自体のクリック機能は維持されます
- **管理画面・フロントエンド両対応**: アドミンバーが表示されるすべての場所で動作します
- **軽量実装**: インラインCSSと最小限のJavaScriptのみで動作し、パフォーマンスへの影響がありません

## インストール

### 手動インストール

1. このプラグインフォルダ全体を `/wp-content/plugins/` ディレクトリにアップロード
2. WordPressの管理画面で「プラグイン」メニューからプラグインを有効化

### 有効化

1. WordPress管理画面にログイン
2. **プラグイン** → **インストール済みプラグイン** に移動
3. **NExT Disable Admin Bar Hover** を見つけて「有効化」をクリック

## 使い方

プラグインを有効化するだけで自動的に機能します。特別な設定は必要ありません。

有効化後、アドミンバーの右側のメニュー項目（例：ユーザー名、サイト名など）にマウスオーバーしても、サブメニューが表示されなくなります。

## 動作要件

- WordPress 6.5 以上
- PHP 7.4 以上（CI では PHP 8.3 / 8.4 でテスト）

## 対象となるメニュー

このプラグインは、以下のような `#wp-admin-bar-top-secondary` に含まれるメニュー項目に影響します：

- ユーザーアカウントメニュー
- サイト切り替えメニュー（マルチサイトの場合）
- その他のセカンダリメニュー項目

## アンインストール

1. WordPress管理画面の「プラグイン」メニューから「NExT Disable Admin Bar Hover」を無効化
2. 「削除」をクリックしてプラグインを完全に削除

## 技術詳細

このプラグインは、以下のCSSルールとJavaScriptを適用することで機能を実現しています：

- サブメニューの `display: none` による非表示化
- 親メニューの `pointer-events: none` によるホバーイベントの無効化
- リンク自体の `pointer-events: auto` によるクリック機能の維持
- カスタムクラス `next-dah-open` の付与によるクリック時のサブメニュー表示（JavaScript）
- アドミンバー外クリック時のサブメニューを閉じる動作（JavaScript）

## ライセンス

GPL v2 or later

## 変更履歴

### 1.2.0
- PHPStan（レベル8）を導入し、CI に静的解析ジョブを追加
- Linter 系依存パッケージのセキュリティ脆弱性対応（PHPCS 3.13.6 / WPCS 3.4.1 / PHPCSUtils 1.2.3）
- README の動作要件をプラグインヘッダーと統一（WordPress 6.5以上 / PHP 7.4以上）

### 1.1.1
- プラグイン名の表記を NExT に統一

### 1.1.0
- サブメニューをクリックで表示するように変更
- アドミンバー外クリックでサブメニューを閉じる機能を追加

### 1.0.0
- 初回リリース
- アドミンバーのトップセカンダリメニューのホバー機能を無効化

## サポート

このプラグインに関する問題や提案がある場合は、GitHubのIssuesセクションでお知らせください。

## 作者

NExT-Season（https://next-season.net）

## 貢献

プルリクエストを歓迎します。大きな変更の場合は、まずIssueを開いて変更内容を議論してください。
