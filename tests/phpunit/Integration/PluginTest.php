<?php

namespace NextDisableAdminbarHover\Tests\Integration;

use WP_UnitTestCase;

class PluginTest extends WP_UnitTestCase {

	public function test_plugin_class_exists(): void {
		$this->assertTrue( class_exists( 'Disable_AdminBar_Hover_Plugin' ) );
	}

	public function test_admin_enqueue_scripts_hooked(): void {
		$this->assertNotFalse( has_action( 'admin_enqueue_scripts' ) );
	}

	public function test_wp_enqueue_scripts_hooked(): void {
		$this->assertNotFalse( has_action( 'wp_enqueue_scripts' ) );
	}

	public function test_wp_footer_hooked(): void {
		$this->assertNotFalse( has_action( 'wp_footer' ) );
	}

	public function test_admin_footer_hooked(): void {
		$this->assertNotFalse( has_action( 'admin_footer' ) );
	}

	/**
	 * 旧版の有無に応じて、フックが登録される／されないことを確認する.
	 */
	public function test_init(): void {
		// 旧版クラスは一度定義すると消せないため、「旧版なし」のケースを先に置く.
		$test_cases = array(
			array(
				'test_condition_name' => '旧版なし・管理画面フッター => 登録される',
				'legacy'              => false,
				'hook'                => 'admin_footer',
				'expected'            => true,
			),
			array(
				'test_condition_name' => '旧版なし・フロントのフッター => 登録される',
				'legacy'              => false,
				'hook'                => 'wp_footer',
				'expected'            => true,
			),
			array(
				'test_condition_name' => '旧版あり・管理画面フッター => 登録されない',
				'legacy'              => true,
				'hook'                => 'admin_footer',
				'expected'            => false,
			),
		);

		foreach ( $test_cases as $case ) {
			// 旧版が有効な状態を再現する.
			if ( $case['legacy'] && ! class_exists( 'Disable_AdminBar_Hover', false ) ) {
				class_alias( self::class, 'Disable_AdminBar_Hover' );
			}

			// 既存のフックを外してから起動し、新たに登録されたかを見る.
			remove_all_actions( $case['hook'] );
			\Disable_AdminBar_Hover_Plugin::init();

			$this->assertSame( $case['expected'], has_action( $case['hook'] ), $case['test_condition_name'] );
		}
	}
}
