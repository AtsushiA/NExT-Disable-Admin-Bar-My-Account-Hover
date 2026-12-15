#! /usr/bin/env bash
# PluginCheckをこのプラグインに対して実行（Docker不要: SQLiteドロップイン+ wp- cli. phar）
set -euo pipefail
cd "$(dirname "$0")/.."

SLUG="$(basename "$PWD")"
BASE="${TMPDIR:-/tmp}/plugin-check-wp"
WP_DIR="$BASE/wp"
PHAR="$BASE/wp-cli.phar"

mkdir -p "$WP_DIR"

# 1. WordPressコア（初回のみ取得）
if [ ! -f "$WP_DIR/wp-includes/version.php" ]; then
	curl -s https://wordpress.org/latest.tar.gz | tar --strip-components=1 -xzm -C "$WP_DIR"
fi

# 2. SQLiteドロップイン（MySQL不要）
if [ ! -f "$WP_DIR/wp-content/db.php" ]; then
	curl -sL https://downloads.wordpress.org/plugin/sqlite-database-integration.zip -o "$BASE/sqi.zip"
	unzip -q "$BASE/sqi.zip" -d "$WP_DIR/wp-content/plugins/"
	cp "$WP_DIR/wp-content/plugins/sqlite-database-integration/db.copy" "$WP_DIR/wp-content/db.php"
fi

# 3. wp-cli.phar（キャッシュ）
if [ ! -f "$PHAR" ]; then
	curl -sL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o "$PHAR"
	chmod +x "$PHAR"

# 3.5 wp- config .php生成（SQLiteドロップイン用ダミー定数）
if [ ! -f "$WP_DIR/wp-config.php" ]; then
	php"$PHAR"--path="$WP_DIR" config create -- dbname=wordpress_test -- dbuser=root --dbpass= --dbhost=localhost --skip-check
fi
fi


#3.6未インストールならWordPressをインストール
if ! php "$PHAR" --path="$WP_DIR" core is-installed >/dev/null 2>&1 ; then
	php "$PHAR" --path="$WP_DIR"  core install --url=http://127.0.0.1:9400 --title="Plugin Check" --admin_user=admin --admin_password=password --admin_email=admin@localhost.test --skip-email
fi
# 4.プラグイン配置（自プラグイン+PluginCheck）
rm -rf "$WP_DIR/wp-content/plugins/$SLUG"
mkdir -p "$WP_DIR/wp-content/plugins/$SLUG"
rsync -a --exclude=".git" --exclude="node_modules" --exclude="tests" --exclude="vendor" ./ "$WP_DIR/wp-content/plugins/$SLUG/"
rm -rf "$WP_DIR/wp-content/plugins/plugin-check"
curl -sL https://downloads.wordpress.org/plugin/plugin-check.zip -o "$BASE/pcp.zip"
	unzip -q "$BASE/pcp.zip" -d "$WP_DIR/wp-content/plugins/"

# 5.有効化してチェック実行
php "$PHAR" --path="$WP_DIR" plugin activate "$SLUG"  plugin-check
php "$PHAR" --path="$WP_DIR" plugin check "$SLUG" \
	--categories=general,performance,accessibility,security \
	--exclude-directories=vendor,tests,node_modules \
	--ignore-warnings
