# frozen_string_literal: true

# 【追加】spec/models/contact_spec.rb
# Contactモデル（お問い合わせのデータ構造とバリデーション）が正しく動作するかを検証するテストファイル

# Railsのテスト環境とRSpecの設定を読み込む
require 'rails_helper'

# Contactモデルの単体テスト（モデルスペック）を開始
RSpec.describe Contact, type: :model do
  # ① テストの土台を作る( valid_attributes )
  # すべての項目が正しく入力された、お問い合わせ内容のベースを変数に格納する
  # 各テストではこの内容を一部だけ上書き(merge)して使う
  let(:valid_attributes) do
    {
      name: 'テスト太郎',
      email: 'test@example.com',
      relationship: '本人',
      category: 'その他',
      message: 'お問い合わせ内容です',
      terms_of_service: true
    }
  end

  # すべての項目が正しく入力されている場合に有効になるか確認する
  it 'すべての項目が正しく入力されている場合は有効であること' do
    # ② 正常系: すべて正しい場合
    # 正しい内容でContactオブジェクトを作る（DBには保存しない）
    contact = Contact.new(valid_attributes)
    # バリデーションに通って「有効（true）」になることを期待する
    expect(contact).to be_valid
  end

  # name（お名前）に関するテストをひとまとめにするブロック
  context 'name について' do
    # お名前が空欄のときに登録できない（無効になる）か確認する
    it '空欄の場合は無効であること' do
      # ③ 項目ごとの異常系テスト
      # 正しい内容をベースに、nameだけ空文字に上書きする
      # merge:ハッシュの一部だけを上書きするメソッド
      # merge(name: ''):name だけを空文字に書き換えた、新しいハッシュを作成
      contact = Contact.new(valid_attributes.merge(name: ''))
      # バリデーションに通らず「無効」になることを期待する
      expect(contact).to be_invalid
    end
  end

  # email（メールアドレス）に関するテストをひとまとめにするブロック
  context 'email について' do
    # メールアドレスが空欄のときに登録できないか確認する
    it '空欄の場合は無効であること' do
      # emailだけ空文字に上書きする
      contact = Contact.new(valid_attributes.merge(email: ''))
      # バリデーションに通らず「無効」になることを期待する
      expect(contact).to be_invalid
    end

    # メールアドレスが「@」を含まないなど不正な形式のときに登録できないか確認する
    it '不正な形式の場合は無効であること' do
      # emailだけ不正な形式の文字列に上書きする
      contact = Contact.new(valid_attributes.merge(email: 'invalid-email'))
      # バリデーションに通らず「無効」になることを期待する
      expect(contact).to be_invalid
    end

    # メールアドレスが正しい形式のときに登録できる（有効になる）か確認する
    it '正しい形式の場合は有効であること' do
      # emailだけ正しい形式の文字列に上書きする
      contact = Contact.new(valid_attributes.merge(email: 'valid@example.com'))
      # バリデーションに通って「有効」になることを期待する
      expect(contact).to be_valid
    end
  end

  # relationship（ご本人様との関係）に関するテストをひとまとめにするブロック
  context 'relationship について' do
    # ご本人様との関係が未選択(空欄)のときに登録できないか確認する
    it '空欄の場合は無効であること' do
      # relationshipだけ空文字に上書きする
      contact = Contact.new(valid_attributes.merge(relationship: ''))
      # バリデーションに通らず「無効」になることを期待する
      expect(contact).to be_invalid
    end
  end

  # category（お問い合わせの種類）に関するテストをひとまとめにするブロック
  context 'category について' do
    # お問い合わせの種類が未選択(空欄)のときに登録できないか確認する
    it '空欄の場合は無効であること' do
      # categoryだけ空文字に上書きする
      contact = Contact.new(valid_attributes.merge(category: ''))
      # バリデーションに通らず「無効」になることを期待する
      expect(contact).to be_invalid
    end
  end

  # message（お問い合わせ詳細）に関するテストをひとまとめにするブロック
  context 'message について' do
    # お問い合わせ内容が空欄のときに登録できないか確認する
    it '空欄の場合は無効であること' do
      # messageだけ空文字に上書きする
      contact = Contact.new(valid_attributes.merge(message: ''))
      # バリデーションに通らず「無効」になることを期待する
      expect(contact).to be_invalid
    end

    # お問い合わせ内容が201文字(上限超え)のときに登録できないか確認する
    it '200文字を超える場合は無効であること' do
      # messageだけ201文字の文字列に上書きする
      contact = Contact.new(valid_attributes.merge(message: 'a' * 201))
      # バリデーションに通らず「無効」になることを期待する
      expect(contact).to be_invalid
    end

    # お問い合わせ内容がちょうど200文字(上限)のときに登録できる（有効になる）か確認する
    it '200文字以内の場合は有効であること' do
      # messageだけ200文字の文字列に上書きする
      contact = Contact.new(valid_attributes.merge(message: 'a' * 200))
      # バリデーションに通って「有効」になることを期待する
      expect(contact).to be_valid
    end
  end

  # terms_of_service（利用規約への同意）に関するテストをひとまとめにするブロック
  context 'terms_of_service について' do
    # 利用規約に同意(チェック)していないときに登録できないか確認する
    it 'falseの場合は無効であること' do
      # terms_of_serviceだけfalseに上書きする
      contact = Contact.new(valid_attributes.merge(terms_of_service: false))
      # バリデーションに通らず「無効」になることを期待する
      expect(contact).to be_invalid
    end

    # 利用規約に同意(チェック)しているときに登録できる（有効になる）か確認する
    it 'trueの場合は有効であること' do
      # terms_of_serviceだけtrueに上書きする
      contact = Contact.new(valid_attributes.merge(terms_of_service: true))
      # バリデーションに通って「有効」になることを期待する
      expect(contact).to be_valid
    end
  end
end
