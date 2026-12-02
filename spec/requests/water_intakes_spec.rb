# frozen_string_literal: true

# spec/requests/water_intakes_spec.rb
# WaterIntakesController( 飲水記録の登録・一覧・削除 )を正常系・異常系の両面から検証
# 補足：例外が発生することを直接確認する

# Railsのテスト環境とRSpecの設定を読み込む
require 'rails_helper'

# WaterIntakesController の request spec を開始
RSpec.describe 'WaterIntakes', type: :request do
  # テスト用のユーザーを作成（体重60kgを設定しておく）
  let(:user) do
    User.create!(email: "test_#{SecureRandom.hex(4)}@example.com", password: 'password123',
                 terms_of_service: true, weight: 60)
  end

  # travel_to 中でもその時点の現在時刻（固定時刻）基準で1時間前の時刻文字列を返すメソッドに変更
  def past_time_str
    # 呼び出し時点の現在時刻から1時間前を「HH:MM」形式で返す
    1.hour.ago.strftime('%H:%M')
  end

  # 各テストの実行前にログイン状態にしておく
  before do
    sign_in user
  end

  # index アクションのテストグループ
  describe 'GET /water_intakes' do
    # 体重が未設定のユーザーがアクセスした場合のテスト
    context '体重が未設定の場合' do
      # 体重を未設定（nil）に更新しておく
      before { user.update!(weight: nil) }

      it '体重設定画面にリダイレクトされ、アラートが表示されること' do
        # 飲水記録一覧ページにアクセス
        get water_intakes_path

        # ユーザー登録編集ページへのリダイレクトであることを確認
        expect(response).to redirect_to(edit_user_registration_path)
        # リダイレクト先に実際に遷移する
        follow_redirect!
        # 体重未設定時のアラートメッセージが表示されていることを確認
        expect(response.body).to include('体重を設定してください')
      end
    end

    # 体重が設定済みのユーザーがアクセスした場合のテスト
    context '体重が設定済みの場合' do
      it '一覧ページが200 OKで正常に表示されること' do
        # 飲水記録一覧ページにアクセス
        get water_intakes_path

        # 200 OK が返ってくることを確認
        expect(response).to have_http_status(:ok)
      end
    end
  end

  # create アクションのテストグループ
  describe 'POST /water_intakes' do
    # 許可された amount_ml で送信した場合のテスト
    context '許可された amount_ml で送信した場合' do
      it '記録が保存され、記録成功メッセージが表示されること' do
        # テスト実行時刻に関わらず「今日（Time.zone.today）」の過去時刻になるよう固定時刻内で実行
        # recorded_atの「未来は無効」判定や「今日の合計」への算入が、実行タイミング(深夜0時付近など)によって不安定にならないよう時刻を固定している
        travel_to Time.zone.local(2026, 11, 30, 15, 0, 0) do
          # Turbo Stream形式でPOSTリクエストを送信（150mlを記録）
          post water_intakes_path, params: { amount_ml: 150, recorded_at: past_time_str }, as: :turbo_stream

          # WaterIntake のレコードが1件増えていることを確認
          expect(WaterIntake.count).to eq(1)
          # 200 OK が返ってくることを確認
          expect(response).to have_http_status(:ok)
          # 記録成功メッセージ「記録しました!」がレスポンスに含まれることを確認
          expect(response.body).to include('記録しました!')
        end
      end
    end

    # 許可されていない amount_ml で送信した場合のテスト
    context '許可されていない amount_ml で送信した場合' do
      it '記録が保存されず、エラーメッセージが表示されること' do
        # 許可リストに含まれない999mlでPOSTリクエストを送信
        post water_intakes_path, params: { amount_ml: 999, recorded_at: past_time_str }, as: :turbo_stream

        # WaterIntake のレコードが増えていないことを確認
        expect(WaterIntake.count).to eq(0)
        # 「不正な水分量が送信されました」のエラーメッセージが表示されることを確認
        expect(response.body).to include('不正な水分量が送信されました')
      end
    end

    # recorded_at（時刻）が空で送信した場合のテスト
    context '時刻が空で送信した場合' do
      it '記録が保存されず、エラーメッセージが表示されること' do
        # recorded_atを空文字にしてPOSTリクエストを送信
        post water_intakes_path, params: { amount_ml: 150, recorded_at: '' }, as: :turbo_stream

        # WaterIntake のレコードが増えていないことを確認
        expect(WaterIntake.count).to eq(0)
        # 「時刻を入力してください」のエラーメッセージが表示されることを確認
        expect(response.body).to include('時刻を入力してください')
      end
    end

    # 合計が目標水分量を達成する場合のテスト
    context '合計が目標水分量を達成する場合' do
      # 体重のバリデーション範囲(20〜200kg)に収まるよう、20kgに変更する(目標 = 20kg × 30ml = 600ml)
      before { user.update!(weight: 20) }

      it '記録が保存され、目標達成メッセージが表示されること' do
        # 【追加】テスト実行中の「現在時刻」を日中の15時に固定する
        travel_to Time.zone.local(2026, 11, 30, 15, 0, 0) do
          # 目標600mlに近づけるため、事前に許可リスト内の値で450ml分の記録を作成しておく(200+250=450)
          WaterIntake.create!(user: user, amount_ml: 200, recorded_at: 3.hours.ago)
          # 2件目の事前記録を追加する
          WaterIntake.create!(user: user, amount_ml: 250, recorded_at: 2.hours.ago)

          # 残り150mlをPOSTすることで、合計450+150=600mlとなり目標を達成する
          post water_intakes_path, params: { amount_ml: 150, recorded_at: past_time_str }, as: :turbo_stream

          # 事前の2件 + 今回の1件で、合計3件に増えていることを確認する
          expect(WaterIntake.count).to eq(3)
          # 200 OK が返ってくることを確認
          expect(response).to have_http_status(:ok)
          # 目標達成メッセージ「🎉 目標を達成しました! 🎉」が表示されることを確認
          expect(response.body).to include('🎉 目標を達成しました! 🎉')
        end
      end
    end
  end

  # destroy アクションのテストグループ
  describe 'DELETE /water_intakes/:id' do
    # テスト用の飲水記録を事前に1件作成しておく
    let!(:water_intake) do
      WaterIntake.create!(user: user, amount_ml: 150, recorded_at: 1.hour.ago)
    end

    # 自分の記録を削除する場合のテスト
    context '自分の記録を削除する場合' do
      it '記録が削除され、削除成功メッセージが表示されること' do
        # 削除前後でレコード数が1件減ることを確認
        expect do
          delete water_intake_path(water_intake), as: :turbo_stream
        end.to change(WaterIntake, :count).by(-1)

        # 200 OK が返ってくることを確認
        expect(response).to have_http_status(:ok)
        # 削除成功メッセージ「記録を削除しました」が表示されることを確認
        expect(response.body).to include('記録を削除しました')
      end
    end

    # 他人の記録を削除しようとした場合のテスト
    context '他人の記録を削除しようとした場合' do
      # 他人のユーザーを作成
      let(:other_user) do
        User.create!(email: "other_#{SecureRandom.hex(4)}@example.com", password: 'password123',
                     terms_of_service: true, weight: 60)
      end
      # 他人の飲水記録を作成
      let!(:other_users_water_intake) do
        WaterIntake.create!(user: other_user, amount_ml: 150, recorded_at: 1.hour.ago)
      end

      # テストタイトルを「例外が発生すること」ではなく「404が返ること」に合わせた表現に変更
      it '404エラーが返され、記録が削除されないこと' do
        # current_user.water_intakes.find では見つからないため、404(RecordNotFound)が発生することを確認する
        # request specでは例外はRailsが自動でキャッチし404レスポンスに変換するため、raise_errorではなくresponseで検証する
        delete water_intake_path(other_users_water_intake), as: :turbo_stream

        # レスポンスが404 Not Foundになっていることを確認する
        expect(response).to have_http_status(:not_found)

        # 他人の記録が削除されずに残っていることを確認(自分の記録と合わせて2件)
        expect(WaterIntake.count).to eq(2)
      end
    end
  end
end
