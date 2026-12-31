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

## 開発・テスト

このプラグインの開発・テストは **WordPress Playground**（`@wp-playground/cli`）ベースです。Docker / wp-env は不要で、テスト DB は SQLite ドロップインで動作します。

### 前提

- Node.js 20.18 以上
- PHP 8.x（ PHPUnit のローカル実行に必要）
- Composer（PHP 系開発ツール）

### セットアップ

```bash
npm ci
composer install
```

### 開発サイト

```bash
npm run playground
```

`http://127.0.0.1:9400` に Playground が起動し、プロジェクト内のプラグインがマウントされ、管理者は自動ログインされます（ユーザー: `admin` / パスワード: `password`）。初回起動時は PHP(WASM) と WordPress のダウンロードのため数分かかります。永続化されたサイトは `npx wp-playground-cli start --reset` で作り直せます。

### E2Eテスト（ Playwright）

ターミナル1でサーバーを起動し、ターミナル2でテストを実行します:

```bash
npm run test:e2e :server   # ターミナル1: Playground サーバー（ポート9400）
npm run test:e2e           # ターミナル2: Playwright テスト
```

### PHPUnit（ユニット＋統合）

```bash
 npm run test:phpunit
```

内部では `bin/install- wps-tests. sh` が WordPress コアとテストスイートを取得し（ Git クローン、svn 不要）、SQLite ドロップインでテスト用 DB を構築します。手動実行する場合:

```bash
bash bin/ install-wp-tests.sh wordpress_test root '' 127.0.0.1 latest true
WP_TESTS_DIR="${TMPDIR:- /tmp}/wordpress- tests-lib" vendor/bin/phpunit --bootstrap tests/phpunit/bootstrap.php
```

### プラグインチェック（Plugin Check）

```bash
 npm run plugin-check
```

`bin/plugin- check.sh` が WP コア＋ SQLite ドロップイン＋ `wp -cli. phar` を使い、Docker  なしで `wp plugin check` と同等の検査を実行します。

### CI（ GitHub Actions）

`.github/workflows/ci.yml` のジョブはすべて Docker 不要です:

| ジョブ | 実行方式 |
|---|---|
| phpcs / PHPStan | ホスト PHP による静的解析 |
|PHPUnit（ WP latest/6.8 × PHP 8.3/8.4） | SQLite ドロップイン上の PHPUnit |
| Plugin Check | `bin/plugin- check.sh`（SQLite + wp-cli. phar） |
| E2E | WordPress Playground サーバー上の Playwright |

## ライセンス

GPL v2 or later

## 変更履歴

### 1.2.2
- [ その他 ] CI: WordPress 最新版を API で取得してテスト
- [ その他 ] E2E ログインの安定化

### 1.2.1
- [ 不具合修正 ] 旧バージョンが有効な状態で新しい zip を追加して有効化すると、致命的エラーになる不具合を修正
- [ 不具合修正 ] 配布 zip のフォルダ名が 1.1.1 以前と異なり、上書き更新されず別プラグインとして追加される不具合を修正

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
