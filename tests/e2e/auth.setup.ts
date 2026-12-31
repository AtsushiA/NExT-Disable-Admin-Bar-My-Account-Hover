import { test as setup, expect } from '@wordpress/e2e-test-utils-playwright';

const authFile = 'tests/e2e/.auth/user.json';

setup( 'authenticate', async ( { page, baseURL } ) => {
	// Playground は初回表示が遅く、既定の 30 秒では足りないことがある.
	setup.setTimeout( 120000 );

	// Blueprint の login ステップにより Playground は初回リクエストで自動ログインする.
	await page.goto( `${ baseURL }/wp-admin/` );

	const adminBody = page.locator( 'body.wp-admin' );

	// 自動ログインされなかった場合のみフォームからログインする.
	// ユーザー名が入力済みのログイン画面では、WordPress の wp_attempt_focus が
	// 読み込み 200ms 後にパスワード欄を空にするため、fill() だと入力が消えて送信されないことがある.
	// 値の設定と送信を 1 回の evaluate で行い、競合を避ける.
	if ( ! ( await adminBody.isVisible() ) ) {
		await page.goto( `${ baseURL }/wp-login.php` );
		await Promise.all( [
			page.waitForURL( /\/wp-admin\//, { timeout: 60000 } ),
			page.locator( '#loginform' ).evaluate( ( form: HTMLFormElement ) => {
				( form.querySelector( '#user_login' ) as HTMLInputElement ).value = 'admin';
				( form.querySelector( '#user_pass' ) as HTMLInputElement ).value = 'password';
				form.submit();
			} ),
		] );
	}

	// Playground の管理画面は初回表示が遅いため、既定の 5 秒より長く待つ.
	await expect( adminBody ).toBeVisible( { timeout: 60000 } );
	await page.context().storageState( { path: authFile } );
} );
