# frozen_string_literal: true

# 文字列リテラルを凍結（メモリ節約・パフォーマンス向上）

# config/environments/development.rb

# Railsの時間関連のメソッドを使えるようにする
require 'active_support/core_ext/integer/time'

# 開発環境の設定を開始
Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.
  # この設定が config/application.rb より優先される

  # ===== 基本設定 =====
  # In the development environment your application's code is reloaded any time
  # it changes. This slows down response time but is perfect for development
  # since you don't have to restart the web server when you make code changes.
  # コードの変更を自動的に反映する(クラスをキャッシュしない)
  # config.cache_classes = false

  # config.cache_classes = false の代わりに新しい書き方を使う
  # コードを書き換えたとき、サーバーを再起動せずに自動で読み直し（リロード）する設定
  config.enable_reloading = true

  # Do not eager load code on boot.
  # 起動時にすべてのコードを読み込まない(高速起動)
  config.eager_load = false

  # ===== エラー表示とキャッシュ =====
  # Show full error reports.
  # エラー画面に詳細な情報を表示する
  config.consider_all_requests_local = true

  # Enable server timing
  # サーバーのパフォーマンス情報を記録する
  config.server_timing = true

  # ===== キャッシュ設定 =====
  # Enable/disable caching. By default caching is disabled.
  # Run rails dev:cache to toggle caching.
  # tmp/caching-dev.txt ファイルが存在する場合
  if Rails.root.join('tmp/caching-dev.txt').exist?
    # キャッシュを有効化
    config.action_controller.perform_caching = true
    # フラグメントキャッシュのログを記録
    config.action_controller.enable_fragment_cache_logging = true

    # メモリにキャッシュを保存
    config.cache_store = :memory_store
    # 静的ファイルのキャッシュ期間を2日に設定
    config.public_file_server.headers = {
      'Cache-Control' => "public, max-age=#{2.days.to_i}"
    }
  else
    # キャッシュを無効化
    config.action_controller.perform_caching = false

    # キャッシュを保存しない
    config.cache_store = :null_store
  end

  # ===== ファイルストレージ設定 =====
  # Store uploaded files on the local file system (see config/storage.yml for options).
  # アップロードされたファイルをローカルに保存
  config.active_storage.service = :local

  # ===== メール設定 =====
  # Don't care if the mailer can't send.
  # メール送信エラーを表示しない
  config.action_mailer.raise_delivery_errors = false

  # メールのキャッシュを無効化
  config.action_mailer.perform_caching = false

  # メール送信時のURL設定(開発環境のホスト名とポート番号)
  config.action_mailer.default_url_options = { host: 'localhost', port: 3000 }
  # letter_opener_web を使う場合（パスワードリセット機能で使います）
  config.action_mailer.delivery_method = :letter_opener_web

  # 開発環境では引き続きletter_opener_webなどを使用する想定
  # Resendを試す場合は以下のコメントアウトを外す
  # config.action_mailer.perform_deliveries = true
  # config.action_mailer.delivery_method = :resend

  # ===== ログ設定 =====
  # Print deprecation notices to the Rails logger.
  # 非推奨の機能を使った場合、ログに記録
  config.active_support.deprecation = :log

  # Raise exceptions for disallowed deprecations.
  # 禁止された非推奨機能を使った場合、エラーを発生
  config.active_support.disallowed_deprecation = :raise

  # Tell Active Support which deprecation messages to disallow.
  # 禁止する非推奨機能の警告リスト(空)
  config.active_support.disallowed_deprecation_warnings = []

  # ===== データベース設定 =====
  # Raise an error on page load if there are pending migrations.
  # マイグレーションが実行されていない場合、エラーページを表示
  config.active_record.migration_error = :page_load

  # Highlight code that triggered database queries in logs.
  # SQLクエリの実行場所をログに記録
  config.active_record.verbose_query_logs = true

  # 【修正】SQLログに「どのコードから呼ばれたか」のタグを追加する設定(Rails 8の新機能)
  config.active_record.query_log_tags_enabled = true

  # 新しく追加されたログ設定
  # バックグラウンド処理（Active Job）を登録したとき、「どのコードの何行目から呼ばれたか」をログに出す設定
  config.active_job.verbose_enqueue_logs = true

  # ===== アセット設定 =====
  # Suppress logger output for asset requests.
  # アセットのログを非表示にする
  config.assets.quiet = true

  # ===== その他の設定 =====
  # Raises error for missing translations.
  # 翻訳が見つからない場合、エラーを発生させる(コメントアウト)
  # config.i18n.raise_on_missing_translations = true

  # Annotate rendered view with file names.
  # 【修正】ビューファイルにファイル名を注釈として自動追加する設定(コメントアウトされていたものをRails 8標準で有効化)
  config.action_view.annotate_rendered_view_with_filenames = true

  # Uncomment if you wish to allow Action Cable access from any origin.
  # Action Cableのリクエスト偽造保護を無効化(コメントアウト)
  # config.action_cable.disable_request_forgery_protection = true

  # コントローラーのアクション（処理）に存在しないコールバック名を指定したとき、気づけるようエラーを出す設定
  config.action_controller.raise_on_missing_callback_actions = true

  # ===== Bullet N+1問題を検出してくれるgem の設定 =====
  config.after_initialize do
    # Bulletを有効化
    Bullet.enable = true
    # ブラウザにアラートを表示
    Bullet.alert = true
    # Bulletのログファイルに記録
    Bullet.bullet_logger = true
    # コンソールに出力
    Bullet.console = true
    # Railsのログに記録
    Bullet.rails_logger = true
    # ページの下部に警告を表示
    Bullet.add_footer = true
  end
end
