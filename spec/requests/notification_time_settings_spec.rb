# frozen_string_literal: true

# 【追加】spec/requests/notification_time_settings_spec.rb
# 通知時間設定(NotificationTimeSettingsController)のupdateアクションを検証するテスト
# 【概要】
# ユーザーが通知時間設定画面で8つの時間帯を入力・保存できることを検証するテスト
# (詳細: ログイン → 8つの時間を入力 → 保存 → 編集画面へリダイレクト → DB保存確認)

# Rails環境の読み込みやRSpecのテスト用ヘルパーを有効化する
require 'rails_helper'

# 通知時間設定画面・更新処理のリクエストスペックを定義する
RSpec.describe 'NotificationTimeSettings', type: :request do
  # ① 準備( テスト用のユーザーを作る )
  # notification_times_confirmed: true にすることで「初回ではない」ユーザーとして扱う
  let(:user) do
    # バリデーションエラー時に例外を出す create! でテストユーザーを作成する
    User.create!(
      # テスト同士のメールアドレス重複を防ぐためランダム文字列を付与する
      email: "test_#{SecureRandom.hex(4)}@example.com",
      # ログイン要件を満たすテスト用パスワードを設定する
      password: 'password123',
      # ユーザー作成バリデーションを通すため利用規約同意を有効にする
      terms_of_service: true,
      # ユーザー作成バリデーションを通すため、体重を設定する
      weight: 60,
      # 初回案内状態ではない通常ユーザーとして扱うため true にする
      notification_times_confirmed: true
    )
  end

  # 各テストの実行前にログイン状態にしておく
  before do
    sign_in user
  end

  # 8つの時間帯すべての「時」「分」「有効フラグ」を含むパラメータを作るヘルパーメソッド
  def full_notification_params
    # ② 入力データを組み立てる( ヘルパーメソッド )
    # User::NOTIFICATION_TIME_FIELDS(8件)を1件ずつ、連番(index)付きで処理する
    User::NOTIFICATION_TIME_FIELDS.each_with_index.with_object({}) do |(field, index), params|
      # 例: wake_up_time → "wake_up_time_hour" というキーを作り、"8"を入れる
      params["#{field[:time_field]}_hour"] = '8'
      # 分は index(0〜7) × 5 にすることで、8件とも違う時刻になるようにする(重複防止)
      params["#{field[:time_field]}_min"] = (index * 5).to_s
      # 有効フラグは全て"1"(オン)にする
      params[field[:enabled_field]] = '1'
    end
  end

  # PATCH /notification_time_setting に対するテスト
  describe 'PATCH /notification_time_setting' do
    # 正常系: 全ての時間帯を入力して保存するケース
    context '8つの時間帯すべての時刻とenabledを入力した場合' do
      it '保存が成功し、編集画面にリダイレクトされること' do
        # ③ 実際にリクエストを送る( テストの本番部分 )
        # 8つ分のパラメータをまとめて送信する
        patch notification_time_setting_path, params: { user: full_notification_params }

        # 302(Found)、つまりリダイレクトが返ってくることを確認する
        expect(response).to have_http_status(:found)
        # 初回ではないユーザーなので、編集画面にリダイレクトされることを確認する
        expect(response).to redirect_to(edit_notification_time_setting_path)

        # ④ データベースの中身を確認する
        # 保存後の最新のユーザー情報をDBから再取得する
        user.reload
        # 起床時刻が「8時00分」で保存されていることを確認する
        expect(user.wake_up_time.strftime('%H:%M')).to eq('08:00')
        # 就寝時刻が「8時35分」(7番目=index7×5=35分)で保存されていることを確認する
        expect(user.bedtime.strftime('%H:%M')).to eq('08:35')
        # 起床の通知が有効(true)になっていることを確認する
        expect(user.wake_up_enabled).to eq(true)
      end
    end
  end
end
