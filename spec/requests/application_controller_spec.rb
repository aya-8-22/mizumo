# frozen_string_literal: true

# spec/requests/application_controller_spec.rb
# ApplicationControllerの「トークン認証ユーザーへのアクセス制限」機能のうち、
# 通常ログインのユーザーには制限がかからないことを検証するリクエストテストファイル

# Railsのテスト環境とRSpecの設定を読み込む
require 'rails_helper'

# ApplicationControllerの共通処理に関するリクエストテストを開始する
RSpec.describe 'ApplicationController', type: :request do
  # テスト用のユーザーを1人作成する（メールアドレスが重複しないようランダムな文字列を付与する）
  let(:user) do
    User.create!(email: "test_#{SecureRandom.hex(4)}@example.com", password: 'password123',
                 terms_of_service: true, weight: 60)
  end

  # 通常のパスワードログインをした場合の動作を確認するテストグループ
  describe '通常ログインしたユーザーのアクセス制限について' do
    # 各テストの前に、Deviseのテスト用ヘルパーでログイン状態を作る
    before { sign_in user }

    # ログインで見られる画面
    # 飲水記録画面（トークン認証でも許可されている画面）へのアクセスを確認するテスト
    # もともと制限対象ではない画面なので、この1件だけでは「制限と無関係だから通っている」可能性も残る
    it '飲水記録画面に制限なくアクセスできること' do
      # 飲水記録一覧画面にアクセスする
      get water_intakes_path

      # 通常ログインなので、ガードされず正常に表示される（ステータス200）ことを確認する
      expect(response).to have_http_status(:success)
    end

    # トークン認証ユーザーなら本来制限される画面
    # トークン認証では制限される画面に、通常ログインならアクセスできることを確認するテスト
    it 'パスワード設定画面（トークン認証では制限される画面）にも制限なくアクセスできること' do
      # トークン経由だと制限されるはずの画面にアクセスする
      get edit_password_setting_path

      # session[:token_authenticated]が立っていないため、ガード処理が実行されず正常に表示されることを確認する
      expect(response).to have_http_status(:success)
    end
  end
end
