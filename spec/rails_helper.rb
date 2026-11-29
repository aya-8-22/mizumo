# RSpecでRails機能を読み込む設定ファイルであることを示すコメント
# spec/rails_helper.rb

# This file is copied to spec/ when you run 'rails generate rspec:install'
# 基本のRSpec設定ファイル（spec/spec_helper.rb）を読み込む
require 'spec_helper'
# テスト環境（RAILS_ENV）が未指定なら 'test' に設定する
ENV['RAILS_ENV'] ||= 'test'
# Railsアプリケーションの起動環境（config/environment.rb）を読み込む
require_relative '../config/environment'
# Prevent database truncation if the environment is production
# 本番環境（production）でテストDB処理が走らないよう即停止して守る安全策
abort('The Rails environment is running in production mode!') if Rails.env.production?
# Uncomment the line below in case you have `--require rails_helper` in the `.rspec` file
# that will avoid rails generators crashing because migrations haven't been run yet
# return unless Rails.env.test?
# Rails向けのRSpec機能（rspec-rails）を読み込む
require 'rspec/rails'
# Add additional requires below this line. Rails is not loaded until this point!

# Requires supporting ruby files with custom matchers and macros, etc, in
# spec/support/ and its subdirectories. Files matching `spec/**/*_spec.rb` are
# run as spec files by default. This means that files in spec/support that end
# in _spec.rb will both be required and run as specs, causing the specs to be
# run twice. It is recommended that you do not name files matching this glob to
# end with _spec.rb. You can configure this pattern with the --pattern
# option on the command line or in ~/.rspec, .rspec or `.rspec-local`.
#
# The following line is provided for convenience purposes. It has the downside
# of increasing the boot-up time by auto-requiring all files in the support
# directory. Alternatively, in the individual `*_spec.rb` files, manually
# require only the support files necessary.
#
# spec/support 配下の補助ファイルを一括読み込みする行（
# Rails.root.glob('spec/support/**/*.rb').sort_by(&:to_s).each { |f| require f }

# Checks for pending migrations and applies them before tests are run.
# If you are not using ActiveRecord, you can remove these lines.
# 未適用マイグレーションの確認・反映を行う例外処理ブロックを開始
begin
  # テスト用DBスキーマを最新状態に保つ（未適用マイグレーションがあれば反映・検知）
  ActiveRecord::Migration.maintain_test_schema!
# マイグレーション未完了エラー（PendingMigrationError）を捕捉して変数 e に入れる
rescue ActiveRecord::PendingMigrationError => e
  # エラー内容を表示してテスト実行を中断する
  abort e.to_s.strip
end
# RSpecの全体設定ブロックを開始（configで各種挙動を指定）
RSpec.configure do |config|
  # Remove this line if you're not using ActiveRecord or ActiveRecord fixtures
  # テスト用フィクスチャ（固定データ）ファイルの置き場所を `spec/fixtures` に指定
  config.fixture_path = Rails.root.join('spec/fixtures')

  # If you're not using ActiveRecord, or you'd prefer not to run each of your
  # examples within a transaction, remove the following line or assign false
  # instead of true.
  # 各テストをトランザクション内で実行し、終了後にDB変更を自動で巻き戻す設定
  config.use_transactional_fixtures = true

  # You can uncomment this line to turn off ActiveRecord support entirely.
  # ActiveRecord機能を丸ごと無効にする設定
  # config.use_active_record = false

  # RSpec Rails uses metadata to mix in different behaviours to your tests,
  # for example enabling you to call `get` and `post` in request specs. e.g.:
  #
  #     RSpec.describe UsersController, type: :request do
  #       # ...
  #     end
  #
  # The different available types are documented in the features, such as in
  # https://rspec.info/features/7-1/rspec-rails
  #
  # You can also this infer these behaviours automatically by location, e.g.
  # /spec/models would pull in the same behaviour as `type: :model` but this
  # behaviour is considered legacy and will be removed in a future version.
  #
  # To enable this behaviour uncomment the line below.
  # フォルダ位置からテスト種別（modelやrequestなど）を自動判定する設定（現在は無効）
  # config.infer_spec_type_from_file_location!

  # Filter lines from Rails gems in backtraces.
  # エラー発生時のバックトレースからRails本体などの不要行を省いて見やすくする設定
  config.filter_rails_from_backtrace!
  # arbitrary gems may also be filtered via:
  # config.filter_gems_from_backtrace("gem name")

  # 【修正】request spec内で sign_in / sign_out などのDeviseヘルパーを使えるようにする設定を追加する
  config.include Devise::Test::IntegrationHelpers, type: :request

  # 【修正】 全テスト内で `travel_to` などの時間操作ヘルパーを呼び出せるように組み込む設定
  config.include ActiveSupport::Testing::TimeHelpers
end
