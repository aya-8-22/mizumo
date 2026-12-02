# frozen_string_literal: true

# config/environments/production.rb
# 本番環境の設定ファイル

# Railsの便利な機能を読み込む
require 'active_support/core_ext/integer/time'

Rails.application.configure do
  # ===== 基本設定 =====
  # このファイルの設定が config/application.rb より優先される
  # Settings specified here will take precedence over those in config/application.rb.

  # 起動時にコードをまとめて読み込み、アクセスごとに再読み込みしない設定（本番向けで高速化）
  # （以前の config.cache_classes = true に代わる新しい書き方）
  config.enable_reloading = false

  # Code is not reloaded between requests.

  # Eager load code on boot. This eager loads most of Rails and
  # your application in memory, allowing both threaded web servers
  # and those relying on copy on write to perform better.
  # Rake tasks automatically ignore this option for performance.
  # 起動時に全コードを読み込む（メモリ使用量↑、速度↑）
  config.eager_load = true

  # ===== エラー表示とキャッシュ =====
  # Full error reports are disabled and caching is turned on.
  # 詳細なエラー画面を表示しない（セキュリティ）
  config.consider_all_requests_local       = false
  # キャッシュを有効化（パフォーマンス向上）
  config.action_controller.perform_caching = true

  # ===== セキュリティ設定 =====
  # Ensures that a master key has been made available in either ENV["RAILS_MASTER_KEY"]
  # or in config/master.key. This key is used to decrypt credentials (and other encrypted files).
  # config.require_master_key = true
  # master.key が必要（暗号化データの復号化用）
  # config.require_master_key = true

  # ===== 静的ファイル配信設定 =====
  # Disable serving static files from the `/public` folder by default since
  # Apache or NGINX already handles this.
  # 環境変数が設定されている場合のみ静的ファイルを配信
  config.public_file_server.enabled = ENV['RAILS_SERVE_STATIC_FILES'].present?

  # ===== アセット設定 =====
  # Compress CSS using a preprocessor.
  # config.assets.css_compressor = :sass
  # CSS 圧縮設定（コメントアウト中）
  # config.assets.css_compressor = :sass

  # Do not fallback to assets pipeline if a precompiled asset is missed.
  # プリコンパイル済みアセットのみ使用
  config.assets.compile = false

  # Sass プロセッサーを無効化（sassc エラーを解決）
  # Sprockets が Sass ファイルを処理しようとするのを防ぐ
  config.assets.configure do |env|
    # Sprockets::SassCompressor が定義されている場合のみ登録解除
    env.unregister_preprocessor('text/css', Sprockets::SassCompressor) if defined?(Sprockets::SassCompressor)
    # Sprockets::ScssTemplate が定義されている場合のみ登録解除
    env.unregister_preprocessor('text/css', Sprockets::ScssTemplate) if defined?(Sprockets::ScssTemplate)
    # Sprockets::SasscProcessor が定義されている場合のみ登録解除
    env.unregister_preprocessor('text/css', Sprockets::SasscProcessor) if defined?(Sprockets::SasscProcessor)
  end

  # Enable serving of images, stylesheets, and JavaScripts from an asset server.
  # config.asset_host = "http://assets.example.com"

  # 【修正】リバースプロキシ(Renderなど)経由でSSL化されていることを前提にする設定
  # Renderはこの仕組みでHTTPS化しているため、Rails 8標準でも推奨されている
  config.assume_ssl = true

  # CDN 使用時の設定（コメントアウト中）
  # config.asset_host = "http://assets.example.com"

  # ===== ファイル送信設定 =====
  # Specifies the header that your server uses for sending files.
  # Web サーバー経由のファイル送信設定（コメントアウト中）
  # config.action_dispatch.x_sendfile_header = "X-Sendfile" # for Apache
  # config.action_dispatch.x_sendfile_header = "X-Accel-Redirect" # for NGINX

  # ===== ファイルストレージ設定 =====
  # Store uploaded files on the local file system (see config/storage.yml for options).
  # アップロードファイルをローカルに保存
  config.active_storage.service = :local

  # ===== Action Cable 設定 =====
  # Mount Action Cable outside main process or domain.
  # config.action_cable.mount_path = nil
  # config.action_cable.url = "wss://example.com/cable"
  # config.action_cable.allowed_request_origins = [ "http://example.com", /http:\/\/example.*/ ]

  # ===== SSL 設定 =====
  # Force all access to the app over SSL, use Strict-Transport-Security, and use secure cookies.
  # 全アクセスを HTTPS に強制（コメントアウト中）
  # config.force_ssl = true
  # 【修正】ヘルスチェック用の/upへのアクセスだけは、HTTPSへのリダイレクトをスキップする設定
  # config.ssl_options = { redirect: { exclude: ->(request) { request.path == "/up" } } }

  # ===== ログ設定 =====
  # ログ（動作記録）を画面の標準出力（STDOUT）に出すようにする設定
  # （Dockerやクラウド環境では、この出力をログ収集の仕組みが拾うため重要）
  config.logger = ActiveSupport::Logger.new($stdout)
                                       # ログの見た目をシンプルな標準フォーマット（日時や重要度など）に整える処理
                                       .tap { |logger| logger.formatter = Logger::Formatter.new }
                                       # ログに「リクエストID」などのタグ（目印）を付けられるようにして、後から追いやすくする処理
                                       .then { |logger| ActiveSupport::TaggedLogging.new(logger) }

  # Prepend all log lines with the following tags.
  # 各ログ行に request_id を追加（追跡用）
  config.log_tags = [:request_id]

  # ===== キャッシュストア設定 =====
  # Use a different cache store in production.
  # Memcached や Redis 使用時の設定（コメントアウト中）
  # config.cache_store = :mem_cache_store

  # 記録するログの細かさを指定する設定
  # 環境変数 RAILS_LOG_LEVEL があればそれを使い、なければ "info"（通常の動作記録）を使う
  config.log_level = ENV.fetch('RAILS_LOG_LEVEL', 'info')

  # ===== バックグラウンドジョブ設定 =====
  # Use a real queuing backend for Active Job (and separate queues per environment).
  # 非同期ジョブの設定（コメントアウト中）
  # config.active_job.queue_adapter     = :resque
  # config.active_job.queue_name_prefix = "app_production"

  # ===== メール設定 =====
  # メール送信時のキャッシュを無効化
  config.action_mailer.perform_caching = false

  # Ignore bad email addresses and do not raise email delivery errors.
  # Set this to true and configure the email server for immediate delivery to raise delivery errors.
  # メール送信エラーを通知
  config.action_mailer.raise_delivery_errors = true

  # 本番環境ではメール送信を有効化
  config.action_mailer.perform_deliveries = true

  # メール配信方法として Resend の HTTP API を指定
  config.action_mailer.delivery_method = :resend

  # Resend の API キー設定
  config.action_mailer.resend_settings = {
    # 環境変数から Resend の API キーを取得
    api_key: ENV.fetch('RESEND_API_KEY', nil)
  }

  # メール内のリンク生成用ホスト設定（本番環境のURL）
  # config.action_mailer.default_url_options = { host: 'mizumo-db-neon.onrender.com', protocol: 'https' }

  # メール内のリンク生成用ホスト設定を独自ドメインに変更
  config.action_mailer.default_url_options = { host: 'mizumo-app.com', protocol: 'https' }

  # デフォルトの送信元アドレス（From）を独自ドメインのアドレスに設定
  config.action_mailer.default_options = { from: 'info@mizumo-app.com' }

  # Render の無料プランではポート 587 がブロックされるため、SMTP 方式ではメール送信できません
  # HTTP API 方式に変更することで、ポート 443（HTTPS）を使用してメール送信できるようにしています
  # 以下は参考のためコメントアウトして残しています
  # メール配信方法として SMTP を指定（Resend 使用）
  # config.action_mailer.delivery_method = :smtp
  # Resend の SMTP 設定を追加
  # config.action_mailer.smtp_settings = {
  # Resend の SMTP サーバーアドレス
  # address: 'smtp.resend.com',
  # SMTP ポート番号（587 は TLS 用）
  # port: 587,
  # SMTP ドメイン
  # domain: 'resend.com',
  # SMTP ユーザー名（Resend では固定で 'resend'）
  # user_name: 'resend',
  # Resend の API キー（環境変数から取得）
  # password: ENV['RESEND_API_KEY'],
  # 認証方式（plain 認証）
  # authentication: 'plain',
  # TLS を自動的に有効化
  # enable_starttls_auto: true
  # }

  # ===== 国際化設定 =====
  # Enable locale fallbacks for I18n (makes lookups for any locale fall back to
  # the I18n.default_locale when a translation cannot be found).
  # 翻訳がない場合、デフォルト言語にフォールバック
  config.i18n.fallbacks = true

  # 【修正】Renderのヘルスチェック(/up へのアクセス)をログに出力しないようにする設定
  config.silence_healthcheck_path = '/up'

  # ===== 非推奨機能の警告設定 =====
  # Don't log any deprecations.
  # 非推奨機能の警告を出力しない
  config.active_support.report_deprecations = false

  # ===== ログフォーマット設定 =====
  # Use default logging formatter so that PID and timestamp are not suppressed.
  # 標準フォーマットでログを出力
  config.log_formatter = Logger::Formatter.new

  # ===== 分散環境用ログ設定 =====
  # Use a different logger for distributed setups.
  # Syslog 使用時の設定（コメントアウト中）
  # require "syslog/logger"
  # config.logger = ActiveSupport::TaggedLogging.new(Syslog::Logger.new "app-name")

  # Renderのホストを許可（Render DBの時に使用していたが、Neonに変更したので現在は使用してない）
  # config.hosts << 'mizumo.onrender.com'

  # Render のホスト名を許可（Neon DBに変更後に使用）
  config.hosts << 'mizumo-db-neon.onrender.com'

  # Renderの独自ドメインのホスト名を許可
  config.hosts << 'mizumo-app.com'

  # 開発段階では全て許可（本番では削除推奨）
  # config.hosts.clear

  # ===== 標準出力へのログ設定 =====
  # 環境変数が設定されている場合、標準出力にログを出力
  if ENV['RAILS_LOG_TO_STDOUT'].present?
    # 標準出力用のロガーを作成
    logger           = ActiveSupport::Logger.new($stdout)
    # ログフォーマットを設定
    logger.formatter = config.log_formatter
    # タグ付きロガーを設定
    config.logger    = ActiveSupport::TaggedLogging.new(logger)
  end

  # ===== データベース設定 =====
  # Do not dump schema after migrations.
  # マイグレーション後に schema.rb を更新しない
  config.active_record.dump_schema_after_migration = false

  # 【修正】本番環境でログに表示するカラムをidだけに制限する設定(個人情報の意図しない表示を防ぐ)
  config.active_record.attributes_for_inspect = [:id]
end
