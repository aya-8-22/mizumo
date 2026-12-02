# frozen_string_literal: true

# spec/models/user_spec.rb
# Userモデル（ユーザーに関するデータ処理や機能）が正しく動作するかを検証するテストファイル
# 4つの機能( weight のバリデーション / トークン生成 / トークン期限切れ判定 / 通知時間の重複チェック )を検証
# 時間が全部違う → 有効
# 時間が完全に一致 → 無効( errors[:base] にエラーが入る点もチェック )
# 「 時:分 」は同じだが「 秒 」だけ違う → それでも無効( 秒は比較の対象外という仕様の確認 )
# 時間は同じだが片方の通知が enabled: false → 有効( 無効な通知は重複チェックの対象外 )
# すべての通知が enabled: false → 有効( 比較する対象が1つもないので、エラーにならない)

# Railsのテスト環境とRSpecの設定を読み込む
require 'rails_helper'

# Userモデルの単体テスト（モデルスペック）を開始
RSpec.describe User, type: :model do
  # テスト用のユーザーデータを事前に作成し、変数 user に格納
  # ランダムなメールアドレスにする
  let(:user) do
    User.create!(email: "test_#{SecureRandom.hex(4)}@example.com", password: 'password123', terms_of_service: true)
  end

  # 体重の範囲バリデーション( 20〜200kg )のテスト
  # 'weight' 項目に関するテストをひとまとめにするブロック
  describe 'weight のバリデーション' do
    # 体重が20kg未満のときに登録できない（無効になる）か確認する
    it '20kg未満の場合は無効であること' do
      # 必須項目を埋めつつ、体重だけ 19 にしたテスト用ユーザーを作る（まだDBには保存しない）
      invalid_user = User.new(weight: 19, email: 'under_weight@example.com', password: 'password123',
                              terms_of_service: true)
      # バリデーション（入力チェック）に通らず「無効（false）」になることを期待する
      expect(invalid_user).not_to be_valid
    end

    # 体重が200kgを超えるときに登録できない（無効になる）か確認する
    it '200kgを超える場合は無効であること' do
      # 体重だけ 201 にしたテスト用ユーザーを作る（※メールアドレスは他と重複しない値にするのがより安全）
      invalid_user = User.new(weight: 201, email: 'under_weight@example.com', password: 'password123',
                              terms_of_service: true)
      # バリデーションに通らず「無効」になることを期待する
      expect(invalid_user).not_to be_valid
    end

    # 境界値（下限）のテスト：体重が 20kg ちょうどなら登録できる（有効になる）か確認する
    it '20kgの場合は有効であること' do
      # 必須項目を埋めつつ、体重を 20 にしたテスト用ユーザーを作る（DB保存はしない）
      valid_user = User.new(weight: 20, email: 'boundary_min@example.com', password: 'password123',
                            terms_of_service: true)
      # バリデーション（入力チェック）に通って「有効（true）」になることを期待する
      expect(valid_user).to be_valid
    end

    # 境界値（上限）のテスト：体重が 200kg ちょうどなら登録できる（有効になる）か確認する
    it '200kgの場合は有効であること' do
      # 必須項目を埋めつつ、体重を 200 にしたテスト用ユーザーを作る（DB保存はしない）
      valid_user = User.new(weight: 200, email: 'boundary_max@example.com', password: 'password123',
                            terms_of_service: true)
      # バリデーションに通って「有効」になることを期待する
      expect(valid_user).to be_valid
    end

    # 体重に数字以外の文字列を入れたときに登録できないか確認する
    it '整数に変換できない文字列の場合は無効であること' do
      # 体重に 'abc' を入れたテスト用ユーザーを作る
      invalid_user = User.new(weight: 'abc', email: 'invalid_weight@example.com', password: 'password123',
                              terms_of_service: true)
      # バリデーションに通らず「無効」になることを期待する
      expect(invalid_user).not_to be_valid
    end
  end

  # generate_one_time_token! メソッドのテストグループ
  describe '#generate_one_time_token!' do
    # トークンが正しく生成されることのテスト
    # 仕様上は「24時間後」だが、テスト実行にはわずかな時間がかかるため、厳密な一致ではなく「現在より未来かどうか」の確認にしている
    it 'トークンが生成され、有効期限が24時間後に設定されること' do
      # トークン生成メソッドを実行
      user.generate_one_time_token!

      # トークンが存在することを確認
      expect(user.token).not_to be_nil
      # 有効期限が現在時刻より未来（およそ24時間後）に設定されていることを確認
      expect(user.token_expires_at).to be > Time.current
    end
  end

  # #token_expired? メソッドのテストグループ
  # 実際に時間を待つ代わりに、update! で時刻を操作することで「未来の状態」「過去の状態」を再現し、メソッドの戻り値を検証している
  describe '#token_expired?' do
    # 有効期限内（未来）の場合のテスト
    it '有効期限内の場合はfalseを返すこと' do
      # 有効期限を未来の時間に設定
      user.update!(token_expires_at: 1.hour.from_now)

      # 期限切れではない（false）ことを確認
      expect(user.token_expired?).to be false
    end

    # 有効期限切れ（過去）の場合のテスト
    it '有効期限が切れている場合はtrueを返すこと' do
      # 有効期限を1時間前の過去に設定
      user.update!(token_expires_at: 1.hour.ago)

      # 期限切れである（true）ことを確認
      expect(user.token_expired?).to be true
    end
  end

  # no_duplicate_notification_times メソッド(通知時間の重複チェック)のテストグループ
  # このメソッドはprivateですが、valid?を呼んだ時に自動で実行されるため、be_valid / be_invalid を使って間接的に動作を確認する
  describe '通知時間の重複チェック' do
    # 通知時間が重複していないケースのテスト
    context '通知時間がすべて異なる場合' do
      it 'validになること' do
        # 起床時刻を6時に設定し、通知を有効化する
        user.wake_up_time = '06:00'
        user.wake_up_enabled = true
        # 朝食時刻を7時に設定し、通知を有効化する(起床時刻とは異なる時間)
        user.breakfast_time = '07:00'
        user.breakfast_enabled = true

        # バリデーションが通ること(エラーが出ないこと)を確認する
        expect(user).to be_valid
      end
    end

    # 同じ「時:分」の通知時間が重複しているケースのテスト
    context '同じ時:分の通知時間が重複している場合' do
      it 'invalidになること' do
        # 起床時刻を6時0分に設定し、通知を有効化する
        user.wake_up_time = '06:00'
        user.wake_up_enabled = true
        # 朝食時刻も同じ6時0分に設定し、通知を有効化する(時刻が完全一致)
        user.breakfast_time = '06:00'
        user.breakfast_enabled = true

        # バリデーションが通らないこと(エラーになること)を確認する
        expect(user).to be_invalid
        # base(個別の属性ではなく全体)にエラーメッセージが追加されていることを確認する
        expect(user.errors[:base]).to be_present
      end
    end

    # 「時:分」は同じだが「秒」だけ異なるケースのテスト(ここが境界値のポイント)
    # 秒まで比較してしまうと「誤差レベルの差」でも別時刻と判定されてしまうため、「時:分」までを比較の基準にしている仕様を確認している
    context '時:分は同じだが秒だけ異なる場合' do
      it '同じ時刻として扱われ、invalidになること' do
        # 起床時刻を6時0分0秒に設定し、通知を有効化する
        user.wake_up_time = Time.zone.parse('2000-01-01 06:00:00')
        user.wake_up_enabled = true
        # 朝食時刻を6時0分30秒に設定し、通知を有効化する(秒だけが異なる)
        user.breakfast_time = Time.zone.parse('2000-01-01 06:00:30')
        user.breakfast_enabled = true

        # 秒は無視されるため、同じ時刻とみなされてエラーになることを確認する
        expect(user).to be_invalid
      end
    end

    # 時刻は重複しているが、片方の通知が無効(enabled: false)になっているケースのテスト
    # 通知オフの項目は「比較対象そのものから除外される」という仕様を確認している
    context '時刻は重複しているが、片方の通知がオフの場合' do
      it 'validになること' do
        # 起床時刻を6時0分に設定し、通知を有効化する
        user.wake_up_time = '06:00'
        user.wake_up_enabled = true
        # 朝食時刻も同じ6時0分に設定するが、通知を無効化する
        user.breakfast_time = '06:00'
        user.breakfast_enabled = false

        # 無効な通知は重複チェックの対象外になるため、validになることを確認する
        expect(user).to be_valid
      end
    end

    # 通知時間が1つも有効になっていないケースのテスト
    # 比較対象が1つしかない(もしくは0個)場合、重複が起こりえないため、チェック処理自体が早期リターンされる設計になっていることを確認している
    context '通知時間がすべて無効(enabled: false)の場合' do
      it 'validになること' do
        # 起床時刻は設定するが、通知自体は無効化する
        user.wake_up_time = '06:00'
        user.wake_up_enabled = false

        # 有効な通知時刻が1つもないため、早期リターンでチェック自体が行われずvalidになることを確認する
        expect(user).to be_valid
      end
    end
  end
end
