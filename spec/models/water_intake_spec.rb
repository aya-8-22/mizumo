# frozen_string_literal: true

# spec/models/water_intake_spec.rb
# WaterIntakeモデル（飲水記録に関するデータ処理や機能）が正しく動作するかを検証するテストファイル

# Railsのテスト環境とRSpecの設定を読み込む
require 'rails_helper'

# WaterIntakeモデルの単体テスト（モデルスペック）を開始
RSpec.describe WaterIntake, type: :model do
  # テスト用のユーザーを事前に作成し、変数 user に格納する（体重60kgを設定）
  # ランダムなメールアドレスにすることで、他のテストと重複してエラーになるのを防ぐ
  let(:user) do
    User.create!(email: "test_#{SecureRandom.hex(4)}@example.com", password: 'password123',
                 terms_of_service: true, weight: 60)
  end

  # バリデーション（入力チェック）に関するテストをひとまとめにするブロック
  describe 'バリデーション' do
    # amount_ml（飲水量）に関するテストをひとまとめにするブロック
    # amount_mlは範囲ではなく、150/200/250という決まった選択肢のどれかしか許可しない(inclusionバリデーション)仕様を確認している
    context 'amount_ml について' do
      # 飲水量が未入力（nil）のときに登録できない（無効になる）か確認する
      it '未入力の場合は無効であること' do
        # amount_mlだけnilにしたテスト用の飲水記録を作る（まだDBには保存しない）
        water_intake = WaterIntake.new(user: user, amount_ml: nil, recorded_at: 1.hour.ago)
        # バリデーションに通らず「無効（true）」になることを期待する
        expect(water_intake).to be_invalid
      end

      # 飲水量が許可リスト(150/200/250)に含まれない値のときに登録できないか確認する
      it '許可リスト外の値の場合は無効であること' do
        # amount_mlに許可リスト外の999を入れたテスト用の飲水記録を作る
        water_intake = WaterIntake.new(user: user, amount_ml: 999, recorded_at: 1.hour.ago)
        # バリデーションに通らず「無効」になることを期待する
        expect(water_intake).to be_invalid
      end

      # 飲水量が許可リストに含まれる値(150)のときに登録できる（有効になる）か確認する
      it '許可リスト内の値( 150 )の場合は有効であること' do
        # amount_mlに許可リスト内の150を入れたテスト用の飲水記録を作る
        water_intake = WaterIntake.new(user: user, amount_ml: 150, recorded_at: 1.hour.ago)
        # バリデーションに通って「有効（true）」になることを期待する
        expect(water_intake).to be_valid
      end
    end

    # recorded_at（記録日時）に関するテストをひとまとめにするブロック
    # 未来に飲んだ記録は記録できないというルールを守るカスタムバリデーションの確認
    context 'recorded_at について' do
      # 記録日時が未入力（nil）のときに登録できないか確認する
      it '未入力の場合は無効であること' do
        # recorded_atだけnilにしたテスト用の飲水記録を作る
        water_intake = WaterIntake.new(user: user, amount_ml: 150, recorded_at: nil)
        # バリデーションに通らず「無効」になることを期待する
        expect(water_intake).to be_invalid
      end

      # 記録日時が未来の時刻のときに登録できないか確認する(カスタムバリデーションの検証)
      it '未来の時刻の場合は無効であること' do
        # recorded_atに1時間後(未来)を入れたテスト用の飲水記録を作る
        water_intake = WaterIntake.new(user: user, amount_ml: 150, recorded_at: 1.hour.from_now)
        # バリデーションに通らず「無効」になることを期待する
        expect(water_intake).to be_invalid
      end

      # 記録日時が過去の時刻のときに登録できる（有効になる）か確認する
      it '過去の時刻の場合は有効であること' do
        # recorded_atに1時間前(過去)を入れたテスト用の飲水記録を作る
        water_intake = WaterIntake.new(user: user, amount_ml: 150, recorded_at: 1.hour.ago)
        # バリデーションに通って「有効」になることを期待する
        expect(water_intake).to be_valid
      end
    end
  end

  # total_amount_for_date メソッド(指定日の合計飲水量を計算する)のテストをひとまとめにするブロック
  # ここからはインスタンスではなく、モデル自体に対して呼ぶ「クラスメソッド」のテスト
  describe '.total_amount_for_date' do
    # 同じ日に複数の記録がある場合、正しく合計されるか確認する
    it '指定した日付の合計飲水量が正しく計算されること' do
      # テスト実行中の「現在時刻」を2026年11月30日 15:00:00 に時間を固定したブロック内を実行
      # 日付をまたぐ処理は実行タイミング(深夜0時付近など)によって結果が不安定になるため、travel_toで「今日」を固定し、テストの再現性を保っている
      travel_to Time.zone.local(2026, 11, 30, 15, 0, 0) do
        # 当日0時＋8時間（8:00）に 150ml 飲んだデータをDBに作成
        WaterIntake.create!(user: user, amount_ml: 150, recorded_at: Time.zone.now.beginning_of_day + 8.hours)
        # 当日0時＋12時間（12:00）に 200ml 飲んだデータをDBに作成
        WaterIntake.create!(user: user, amount_ml: 200, recorded_at: Time.zone.now.beginning_of_day + 12.hours)
        # 1日前（2026年11月29日 15:00）に 250ml 飲んだデータをDBに作成
        WaterIntake.create!(user: user, amount_ml: 250, recorded_at: 1.day.ago)

        # 今日の日付を指定して合計飲水量を取得する
        total = WaterIntake.total_amount_for_date(user, Date.current)
        # 今日の2件(150+200=350)だけが合計され、1日前の250は含まれないこと、つまり「日付でちゃんと絞り込めているか」を確認している
        expect(total).to eq(350)
      end
    end

    # データが1件もない「空の状態」でもエラーにならず0を返せるか、という見落としやすいケースの確認
    it '記録が1件もない場合は0を返すこと' do
      # 記録を何も作らずに、今日の日付を指定して合計飲水量を取得する
      total = WaterIntake.total_amount_for_date(user, Date.current)
      # 合計が0になっていることを確認する
      expect(total).to eq(0)
    end
  end

  # goal_achieved_for_date? メソッド(指定日の目標達成を判定する)のテストをひとまとめにするブロック
  describe '.goal_achieved_for_date?' do
    # 体重のバリデーション範囲(20〜200kg)に収まるよう、5kgから20kgに変更する(目標 = 20kg × 30ml = 600ml)
    # 目標値が「体重 × 30ml」で決まる仕様のため、amount_mlの許可リスト(150/200/250)の組み合わせで、目標値を作りやすい、計算しやすい数字(20kg)にあえて調整している
    before { user.update!(weight: 20) }

    # 合計飲水量が目標以上のときにtrueを返すか確認する
    it '合計が目標以上の場合はtrueを返すこと' do
      # テスト実行中の「現在時刻」を 2026年11月30日 15:00:00 に固定したブロックを開始
      travel_to Time.zone.local(2026, 11, 30, 15, 0, 0) do
        # 目標(600ml)に届くよう、許可リスト内の値を組み合わせて3件の記録を作成する(150+200+250=600)
        WaterIntake.create!(user: user, amount_ml: 150, recorded_at: 3.hours.ago)
        # 2件目の記録を追加する
        WaterIntake.create!(user: user, amount_ml: 200, recorded_at: 2.hours.ago)
        # 3件目の記録を追加する(合計で目標の600mlに到達する)
        WaterIntake.create!(user: user, amount_ml: 250, recorded_at: 1.hour.ago)
        # 目標達成(true)と判定されることを確認する
        expect(WaterIntake.goal_achieved_for_date?(user, Date.current)).to be true
      end
    end

    # 合計飲水量が目標未満のときにfalseを返すか確認する
    it '合計が目標未満の場合はfalseを返すこと' do
      # 体重の変更は行わず、before内の20kg(目標600ml)のままにする
      # 許可リスト内の150mlだけ記録する(目標600mlには届かない)
      WaterIntake.create!(user: user, amount_ml: 150, recorded_at: 1.hour.ago)
      # 目標未達成(false)と判定されることを確認する
      expect(WaterIntake.goal_achieved_for_date?(user, Date.current)).to be false
    end
  end
end
