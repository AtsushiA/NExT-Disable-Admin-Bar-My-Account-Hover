#!/usr/bin/env bash

if [ $# -lt 3 ]; then
	echo "usage: $0 <db-name> <db-user> <db-pass> [db-host] [wp-version] [skip-database-creation]"
	exit 1
fi

DB_NAME=$1
DB_USER=$2
DB_PASS=$3
DB_HOST=${4-localhost}
WP_VERSION=${5-latest}
SKIP_DB_CREATE=${6-false}

TMPDIR=${TMPDIR-/tmp}
TMPDIR=$(echo "$TMPDIR" | sed -e "s/\/$//")
TESTS_BASE="${TMPDIR}/wordpress-tests-lib"
CORE_BASE="${TMPDIR}/wordpress"
WP_TESTS_DIR="${WP_TESTS_DIR-$TESTS_BASE}"
WP_CORE_DIR="${WP_CORE_DIR-$CORE_BASE}"

download() {
	if command -v curl >/dev/null 2>&1; then
		curl -s "$1" >"$2"
	elif command -v wget >/dev/null 2>&1; then
		wget -nv -O "$2" "$1"
	fi
}

# WordPress 開発ミラー (github.com/WordPress/wordpress-develop) の ref:
# trunk /X.Y ブランチ / タグ名。svn 不要、git shallow clone で取得する。
if [[ "$WP_VERSION" == "nightly" || "$WP_VERSION" == "trunk" ]]; then
	DEV_REF="trunk"
elif [[ "$WP_VERSION" == "latest" ]]; then
	download "https://api.wordpress.org/core/version-check/1.7/" "/tmp/wp-latest.json"
	LATEST_VERSION=$(grep -o '"version":"[^"]*"' /tmp/wp-latest.json | sed 's/"version":"//; s/"//' | head -1)
	if [[ -z "$LATEST_VERSION" ]] || ! [[ "$LATEST_VERSION" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?$ ]]; then
		echo "Latest WordPress version could not be found"
		exit 1
	fi
	DEV_REF="$LATEST_VERSION"
else
	DEV_REF="$WP_VERSION"
fi
set -ex

install_wp() {
	if [ -d "$WP_CORE_DIR" ]; then
		return
	fi
	mkdir -p "$WP_CORE_DIR"
	if [[ "$WP_VERSION" == "nightly" || "$WP_VERSION" == "trunk" ]]; then
		git clone --depth 1 --branch trunk https://github.com/WordPress/wordpress-develop.git "$WP_CORE_DIR"
	else
		if [ "$WP_VERSION" == "latest" ]; then
			ARCHIVE_NAME="latest"
		else
			ARCHIVE_NAME="wordpress-${WP_VERSION}"
		fi
		download "https://wordpress.org/${ARCHIVE_NAME}.tar.gz" "${TMPDIR}/wordpress.tar.gz"
		tar --strip-components=1 -zxmf "${TMPDIR}/wordpress.tar.gz" -C "$WP_CORE_DIR"
	fi

	# SQLite ドロップイン: テスト DB は MySQL 不要（初回接続時に SQLite ファイルを自動作成）
	download "https://downloads.wordpress.org/plugin/sqlite-database-integration.zip" "${TMPDIR}/sqlite-plugin.zip"
	mkdir -p "${WP_CORE_DIR}/wp-content/plugins"
	unzip -q "${TMPDIR}/sqlite-plugin.zip" -d "${WP_CORE_DIR}/wp-content/plugins/"
	cp "${WP_CORE_DIR}/wp-content/plugins/sqlite-database-integration/db.copy" "${WP_CORE_DIR}/wp-content/db.php"
}

install_test_suite() {
	if [ ! -d "${WP_TESTS_DIR}/includes" ]; then
		git clone --depth 1 --branch "$DEV_REF" "https://github.com/WordPress/wordpress-develop.git" "${TMPDIR}/wp-dev"
		mkdir -p "${WP_TESTS_DIR}"
		cp -R "${TMPDIR}/wp-dev/tests/phpunit/includes" "${WP_TESTS_DIR}/includes"
		cp -R "${TMPDIR}/wp-dev/tests/phpunit/data" "${WP_TESTS_DIR}/data"
	fi
	if [ ! -f "${WP_TESTS_DIR}/wp-tests-config.php" ]; then
		if [ -f "${TMPDIR}/wp-dev/wp-tests-config-sample.php" ]; then
			cp "${TMPDIR}/wp-dev/wp-tests-config-sample.php" "${WP_TESTS_DIR}/wp-tests-config.php"
		else
			download "https://raw.githubusercontent.com/WordPress/wordpress-develop/${DEV_REF}/wp-tests-config-sample.php" "${WP_TESTS_DIR}/wp-tests-config.php"
		fi
	fi
	sed -i.bak "s|dirname( __FILE__ ) . '/src/'|'${WP_CORE_DIR}/'|" "${WP_TESTS_DIR}/wp-tests-config.php" && rm -f "${WP_TESTS_DIR}/wp-tests-config.php.bak"
	sed -i.bak "s/youremptytestdbnamehere/${DB_NAME}/" "${WP_TESTS_DIR}/wp-tests-config.php" && rm -f "${WP_TESTS_DIR}/wp-tests-config.php.bak"
	sed -i.bak "s/yourusernamehere/${DB_USER}/" "${WP_TESTS_DIR}/wp-tests-config.php" && rm -f "${WP_TESTS_DIR}/wp-tests-config.php.bak"
	sed -i.bak "s/yourpasswordhere/${DB_PASS}/" "${WP_TESTS_DIR}/wp-tests-config.php" && rm -f "${WP_TESTS_DIR}/wp-tests-config.php.bak"
	sed -i.bak "s|localhost|${DB_HOST}|" "${WP_TESTS_DIR}/wp-tests-config.php" && rm -f "${WP_TESTS_DIR}/wp-tests-config.php.bak"
}

install_db() {
	# SQLite ドロップイン方式のため DB 作成は不要。
	# SKIP_DB_CREATE=false かつ mysqladmin があれば従来どおり MySQL DB も作成する。
	if [ "$SKIP_DB_CREATE" != "true" ] && command -v mysqladmin >/dev/null 2>&1; then
		mysqladmin create "$DB_NAME" --user="$DB_USER" --password="$DB_PASS" --host="${DB_HOST%%:*}"
	fi
}

install_wp
install_test_suite
install_db
