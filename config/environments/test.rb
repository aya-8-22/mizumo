# frozen_string_literal: true

# テスト環境（自動テスト実行専用）の設定ファイルであることを示すコメント
# config/environments/test.rb

# 文字列リテラルを凍結（メモリ節約・パフォーマンス向上）
# `1.hour` などの時間計算メソッドを使えるようにする読み込み
require 'active_support/core_ext/integer/time'

# The test environment is used exclusively to run your application's
# test suite. You never need to work with it otherwise. Remember that
# your test database is "scratch space" for the test suite and is wiped
# and recreated between test runs. Don't rely on the data there!

# テスト環境向けのRailsアプリケーション設定ブロックを開始
Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Turn false under Spring and add config.action_view.cache_template_loading = true.
  # 【修正】テスト中にファイルを自動リロードせず、テスト実行を安定・高速化する設定
  config.enable_reloading = false

  # 【修正】テストで送信するメール内リンクの基準ホスト（localhost:3000）を指定
  config.action_mailer.default_url_options = { host: 'localhost:3000' }

  # Eager loading loads your whole application. When running a single test locally,
  # this probably isn't necessary. It's a good idea to do in a continuous integration
  # system, or in some way before deploying your code.
  # CI環境（自動テストサーバー）のときだけ全コードを事前読み込みする設定
  config.eager_load = ENV['CI'].present?

  # Configure public file server for tests with Cache-Control for performance.
  # テスト中に `public/` 配下の静的ファイルを配信できるようにする設定
  config.public_file_server.enabled = true
  # 静的ファイルのブラウザキャッシュ有効期限（1時間）を指定
  config.public_file_server.headers = {
    # キャッシュ公開と最大保存秒数（1時間分）を設定
    'Cache-Control' => "public, max-age=#{1.hour.to_i}"
  }

  # Show full error reports and disable caching.
  # テスト時に詳細なエラー情報を表示する設定
  config.consider_all_requests_local       = true
  # コントローラーのキャッシュ機能を無効化する設定
  config.action_controller.perform_caching = false
  # キャッシュを保存せず毎回破棄するストア（:null_store）を指定
  config.cache_store = :null_store

  # Raise exceptions instead of rendering exception templates.
  # 【修正】 コントローラー側で意図的に rescue_from などで処理している例外は通常どおり表示し、想定外の例外だけをテストで検知できるようにする
  config.action_dispatch.show_exceptions = :rescuable

  # Disable request forgery protection in test environment.
  # テストリクエストを送りやすくするためCSRF保護を無効化する設定
  config.action_controller.allow_forgery_protection = false

  # Store uploaded files on the local file system in a temporary directory.
  # アップロードファイルをテスト用の一時領域（:test）で扱う設定
  config.active_storage.service = :test

  # メール機能のキャッシュを無効化する設定
  config.action_mailer.perform_caching = false

  # Tell Action Mailer not to deliver emails to the real world.
  # The :test delivery method accumulates sent emails in the
  # ActionMailer::Base.deliveries array.
  # 実際にはメール送信せず、テスト用の配列にためて検証できるようにする設定
  config.action_mailer.delivery_method = :test

  # Print deprecation notices to the stderr.
  # 非推奨機能（将来なくなる書き方）の警告を標準エラー出力に出す設定
  config.active_support.deprecation = :stderr

  # Raise exceptions for disallowed deprecations.
  # 許可していない非推奨警告が出たらエラーにして気づかせる設定
  config.active_support.disallowed_deprecation = :raise

  # Tell Active Support which deprecation messages to disallow.
  # エラー扱いにする特定の非推奨警告の一覧（空なので対象なし）
  config.active_support.disallowed_deprecation_warnings = []

  # Raises error for missing translations.
  # 翻訳文が見つからないときにエラーを出す設定
  # config.i18n.raise_on_missing_translations = true

  # Annotate rendered view with file names.
  # 画面描画時にどのビューファイル由来かコメントを付ける設定
  # config.action_view.annotate_rendered_view_with_filenames = true

  # Raise error when a before_action's only/except options reference missing actions
  # 【修正】before_actionのonly/exceptで存在しないアクションを指定した場合にエラーにする設定
  config.action_controller.raise_on_missing_callback_actions = true
end
