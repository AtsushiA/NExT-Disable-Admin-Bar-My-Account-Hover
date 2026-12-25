import { test as setup, expect } from '@wordpress/e2e-test-utils-playwright';

const authFile = 'tests/e2e/.auth/user.json';

setup( 'authenticate', async ( { page, baseURL } ) => {
	await page.goto( `${ baseURL }/wp-login.php` );
	await page.fill( '#user_login', 'admin' );
	await page.fill( '#user_pass', 'password' );
	await page.click( '#wp-submit' );
	// Playground の管理画面は初回表示が遅いため、既定の 5 秒より長く待つ.
	await expect( page.locator( 'body.wp-admin' ) ).toBeVisible( { timeout: 20000 } );
	await page.context().storageState( { path: authFile } );
} );
