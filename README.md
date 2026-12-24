# （高齢者専用）　　ミズモ　 〜水分摂取習慣化・見守りアプリ〜

[![Rails CI](https://github.com/aya-8-22/mizumo/actions/workflows/ci.yml/badge.svg)](https://github.com/aya-8-22/mizumo/actions/workflows/ci.yml)
![Ruby](https://img.shields.io/badge/Ruby-3.3.14-CC342D?logo=ruby&logoColor=white)
![Rails](https://img.shields.io/badge/Rails-8.0.5.2-D30001?logo=rubyonrails&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14%20%2F%20Neon%2016-4169E1?logo=postgresql&logoColor=white)

ミズモ（水＋メモ）は「通知 → ワンタップ記録 → カレンダー可視化」で、高齢者の飲水習慣を支えるWebアプリ   
老年看護の現場で見てきた、脱水・熱中症による救急搬送をきっかけに開発  

- 本番URL : https://mizumo-app.com/
  - テストアカウント
    - メールアドレス : test123@example.com 
    - パスワード : password

- 受賞 : BATTLE OF RUNTEQ vol.7 優秀賞・UXデザイン賞（2026年9月）
- 想定ユーザー : 65〜75歳の比較的元気な高齢者（独居・日中独居・軽度認知障害（MCI）までを含む、飲水制限などがある場合は医師相談を案内）
- 提供価値 : 声掛けに頼らない「思い出し」と、記録の「達成感」による継続

## 設計のこだわり
| 離脱予防のための工夫 | 新規登録の3ステップ |
| :---: | :---: |
| ![離脱予防](https://gyazo.com/96b02d45bfb310e5c963724015bd8e12.png) | ![新規登録の3ステップ](https://gyazo.com/62d2243f4538d72ec6206cb8ce85d2b3.png) |
| ITのバリアフリー設計 | 習慣化の3ステップ |
| ![ITのバリアフリー設計](https://gyazo.com/04affb41eee1081eefe17f1ed7c6f9d5.png) | ![習慣化の3ステップ](https://gyazo.com/ee1e157dfcc16af828ee1cffad672fa0.png) |

## 現在の状況
- 高齢者向けの飲水記録・メール通知・カレンダー : 実装済み
- 通知メールの一般配信 : 動作検証のため送信先を制限中
- 家族・ケアマネジャー向けの見守り通知 : 今後実装予定

---

## 目次
1. [リンク・技術記事・関連ドキュメント](#1-リンク技術記事関連ドキュメント)
2. [主な機能と実装状況](#2-主な機能と実装状況)
3. [技術スタックと選定理由](#3-技術スタックと選定理由)
4. [アーキテクチャ・メール通知](#4-アーキテクチャメール通知)
5. [セットアップ・開発環境構築](#5-セットアップ開発環境構築)
6. [工夫したポイント・検証](#6-工夫したポイント検証)
7. [テスト・品質チェック](#7-テスト品質チェック)

---

## 1. リンク・技術記事・関連ドキュメント
- 画面遷移図: 
[Figma: 画面遷移図](https://www.figma.com/design/l7iMFlNTgmaJq9XJATtulr/%E3%83%9F%E3%82%BA%E3%83%A2-%E7%94%BB%E9%9D%A2%E9%81%B7%E7%A7%BB%E5%9B%B3%E3%80%802026-4-11?node-id=20737-1491&p=f&t=wjplduFKybiUhMFX-0)

- ER図:![ER図](https://gyazo.com/5d0f346bb6e8fb1454d99f0e9b4ff363.png)

- Qiita記事
  - [【Rails】「Rails/StrongParametersExpect」の警告を機械的に直す前に確認すべきこと](https://qiita.com/aYa_72b/items/030cae26601486e74cca)
  - [段階的に進めるRailsバージョンアップ方法〜脆弱性対応と事前テストで安全に進める手順〜](https://qiita.com/aYa_72b/items/36ea66ddfa5551f23043)

- 関連ドキュメント
  - きっかけ、課題の整理、ユーザー、競合調査、提供したい価値、補足資料　[docs/research.md](docs/research.md) 
  - 今後の展望　[docs/business-plan.md](docs/business-plan.md) 
  - 運用メモ（懸念点と対策）[docs/concerns.md](docs/concerns.md) 
  docs/tech-decisions.md
   - 技術・変遷　[docs/tech-decisions.md](docs/tech-decisions.md) 

---

## 2. 主な機能と実装状況
### 2-1. 実装済み（MVP / Should）
- **認証・アカウント**: Devise認証、新規登録・ログイン、体重・メール通知時間・パスワードの設定変更
- **飲水管理**: 体重×30mlの目標飲水量自動計算（持病・体調に応じた医師相談の案内を含む）、ワンタップ記録（水分摂取量150/200/250ml記録/削除）
- **通知・連絡**: メール通知（Resend）、お問い合わせフォーム（Action Mailer + Resend、文字数カウンター、返信導線）
- **可視化・法務**: カレンダー表示（Simple Calendar、達成状況を◯×で確認）、利用規約、プライバシーポリシー、高齢者向けUI、PC・スマートフォン対応


### 2-2. 一部実装済み・要対応
- **ワンタイムトークン認証（自動ログイン）**: 基本導線・確認画面（`GET` で消費せず `POST` で `update_all` により原子的に消費）・アクセス制限は実装済み（PR#180〜#182）
- **トークンのハッシュ保存（未実装）**: `users.token` をハッシュ化して保存・照合する方式へ移行予定。通知の再発行時は古いトークンを失効させる
- **配信制限**: 本番の一般配信は停止中（`ALLOWED_NOTIFICATION_EMAIL` で許可したテスト宛先のみ検証可）
- **メール到達確認**:Gmail、iCloudメールは確認済み。キャリアメール（docomo / au / SoftBank）は未確認

[一般配信を開始する条件](#2-2-1-一般配信を開始する条件)
- **メール送信ログの記録**: `user_id`・メール種別・`message_id`・ステータス・理由
  - ステータス: sent（送信要求成功）/ delivered（配達完了）/ bounced（恒久的な配信失敗）/ complained（迷惑メール報告）
- **Resend Webhook の受信**: 署名検証（なりすまし防止）を行い、次を処理する
  - `email.bounced`: 配信の恒久的な失敗
  - `email.complained`: 迷惑メール報告
  - `email.delivery_delayed`: 一時的な遅延（記録のみ）
- **配信不可アドレスへの送信停止**: 恒久的なバウンス・苦情を受けたユーザーには通知メールを送らない
- **アプリ内エラーの監視**: Sentry等の導入（`NotificationJob` の失敗、DB接続切れ、テンプレート描画エラー、タイムアウトなどを検知）

### 2-3. 未実装・今後検討（Could / 拡張）
- **配信不可の可視化**: 記録画面や管理者に「メールが届いていません」と知らせる
- **見守り機能（未実装）**: 
  - 家族・ケアマネジャーへの飲水通知連携(登録は最大2名、登録時同意が必要)
  - 食事ボタンを押すと、食事由来の水分量を追加する
  - 食事ボタンの操作に合わせて、見守り希望者へ通知する（1日3回）
- **通知チャネル拡張**: LINE Messaging API によるリマインド通知
- **その他**: メールアドレス変更(本人用と見守り者用で分ける)、就寝時の達成状況サマリー通知、内服確認チェックボックス、ネイティブアプリ化、運動量・気温を考慮したカスタマイズ、新規登録時に「医師から水分制限を指示されていません」のチェックボックスの検討


---

## 3. 技術スタックと選定理由
### 3-1. 環境別の構成比較（開発 / テスト・CI / 本番）
| 領域 | 開発環境（Docker Compose） | テスト・CI（GitHub Actions / RSpec） | 本番環境（Render / 外部SaaS） |
| :--- | :--- | :--- | :--- |
| 言語 / FW | Ruby 3.3.14p208 / Rails 8.0.5.2 | 同様 | 同様 |
| DB | PostgreSQL 14（`postgres:14`） | PostgreSQL 14（サービスコンテナ） | Neon（PostgreSQL 16） |
| 非同期キュー / Redis | Sidekiq 7.1.6 / Redis 7（`redis:7-alpine`） | Redis/Sidekiqジョブなし | Sidekiq 7.1.6 / Upstash Redis |
| メール送受信・確認 | `letter_opener_web` 3.0.0（`/letter_opener`） | RSpec（Action Mailer テスト） | Resend（`resend` 1.7.0 / HTTP API）＋ Cloudflare |
| 定期実行 | 手動 Rake タスク（`notification:send_scheduled`） | — | Render Cron Jobs |
| 静的解析・監査 | RuboCop 1.89.0 / Bullet 8.1.3 / `bundle-audit` 0.2.0 | RSpec / RuboCop（`.github/workflows/ci.yml` で自動実行） | 本番デプロイ前にCIで確認 |

### 3-2. 主要技術・Gemの選定理由とトレードオフ
| カテゴリ | 採用技術・Gem（ロック版基準） | 選定理由・トレードオフ |
| :--- | :--- | :--- |
| 言語 / FW | Ruby 3.3.14p208 / Rails 8.0.5.2 | 学習済みMVC基盤。セキュリティ対応のため7.0系から段階アップグレード |
| フロントエンド | Hotwire（`turbo-rails` 2.0.12 / `stimulus-rails` 1.3.4）、Tailwind CSS（`tailwindcss-rails` 2.7.9）、`simple_calendar` 2.4.3、`sassc` 2.4.0 | JS最小限で部分更新を実現。`simple_calendar` 2.4.3 連携のため `sassc` を併用 |
| アセット・サーバー | `puma` 8.1.3、`sprockets-rails` 3.5.2、`importmap-rails` 2.2.3、`jbuilder` 2.15.1 | 標準構成でビルド工程を抑えつつ運用。JSONレスポンスや将来拡張にも対応 |
| 認証・i18n | `devise` 5.0.4、`rails-i18n` 8.1.0、`devise-i18n` 1.16.0 | 保守停滞懸念からSorceryより移行。日本語化と認証基盤を標準化 |
| DB・キュー | `pg` 1.6.3、Sidekiq 7.1.6、`redis` 6.0.0、`connection_pool` 2.5.5 | Render無料DBの30日制限を回避しNeonへ移行。永続ストレージ制約はUpstashで補完 |
| メール・環境変数 | `resend` 1.7.0、Action Mailer、`dotenv-rails` 3.2.0（`development` / `test`） | RenderのSMTPポート制限を回避しHTTPS/443のHTTP APIを採用。SPF/DKIM/DMARCを設定 |
| テスト・品質管理 | `rspec-rails` 7.1.1、`capybara` 3.40.0、`selenium-webdriver` 4.44.0、`rubocop` 1.89.0（`rails` 2.36.0 / `rspec` 3.10.2）、`bundle-audit` 0.2.0（`bundler-audit` 0.9.3）、`bullet` 8.1.3 | 回帰テスト、規約準拠、既知脆弱性チェック、N+1検知を継続（`dotenv-rails`・`letter_opener_web` は開発/テスト用途） |

**補足（Gemグループ・CI前提）**
- `bundle-audit` は `Gemfile` 上 `group :development` 指定のため開発環境で実行
- `dotenv-rails` は `development` / `test`、`rspec-rails` は `test` グループ
- CI（`.github/workflows/ci.yml`）は PostgreSQL 14 サービスと Tailwind CSS ビルドを伴い、RSpec と RuboCop を自動実行します（Redis / Sidekiq 依存のジョブは含まない）。

### 3-3. 検討中・将来拡張（Could）
- LINE Messaging API: メールより馴染みやすい導線として検討（無料枠・フォールバック設計が前提）。
- SendGrid / Mailgun: Resendの配信量超過や詳細分析が必要になった場合の移行候補。

---

## 4. アーキテクチャ・メール通知
### 4-1. 通知メール送信の流れ（定期実行〜配信）

```mermaid
flowchart TD
    CRON["Render Cron Jobs / 手動Rake<br/>(notification:send_scheduled)"] --> SCHED["NotificationScheduler"]
    SCHED -->|"5分刻み・enabledフラグ＆時:分照合"| USERS[("users")]
    SCHED -->|"perform_later"| SIDEKIQ["Sidekiq (default)"]
    SIDEKIQ <-->|"キュー管理"| REDIS[("Redis / Upstash")]
    SIDEKIQ --> JOB["NotificationJob"]
    JOB -->|"形式検証・ALLOWED_NOTIFICATION_EMAIL制限"| MAILER["NotificationMailer<br/>generate_one_time_token!<br/>(有効24時間・再発行で上書き)"]
    MAILER -->|"HTTPS/443"| RESEND["Resend HTTP API"]
    RESEND --> SENIOR["高齢者メール"]
```

### 4-2. ワンタイムログイン〜記録保存の流れ（タップ後）
```mermaid
flowchart TD
    LINK["高齢者メール内のリンク"] -->|"GET: トークン未消費・確認画面表示<br/>(複数通知時は最新以外失効)"| CTRL["TokenAuthenticationsController#show<br/>(layouts/modal)"]
    CTRL -->|"「記録画面へ」ボタンを押す<br/>(POST: update_all で原子的に消費・セッション付与)"| APP["ApplicationController<br/>#restrict_token_authenticated_user_access!"]
    APP -->|"許可: water_intakes / calendars"| DB[("PostgreSQL / Neon")]
    APP -->|"許可外画面"| RESET["フラグ削除・サインアウト・警告表示"]
    RESET --> LOGIN["new_user_session_path"]
```

---

## 5. セットアップ・開発環境構築
### 5-1. 前提条件
- **Docker Compose** での構築を前提としています（`web` / `db` / `redis` / `sidekiq` の4サービス構成）。
- 開発環境は `postgres:14` / `redis:7-alpine` を使用（本番環境は Neon PostgreSQL / Upstash Redis を想定）
- 必要な環境変数は `.env.example` を参照（RAILS_MASTER_KEY、RESEND_API_KEY、ALLOWED_NOTIFICATION_EMAIL 等）

### 5-2. セットアップ手順（Docker Compose）
1. リポジトリを取得して移動する
※ SSH鍵未設定の場合は `https://github.com/aya-8-22/mizumo.git` からクローンしてください。
```bash
git clone git@github.com:aya-8-22/mizumo.git
cd mizumo
```

2. 環境変数ファイルを作成する
※ 現在は誤送信防止・認証確認のため、`ALLOWED_NOTIFICATION_EMAIL` に一致する宛先のみ `NotificationJob` からメール送信される状況（本運用移行時に解除予定）
```bash
cp .env.example .env
```

3. コンテナを起動する
```bash
docker compose up -d
```

4. データベースを作成する（初回のみ・マイグレーション反映）
```bash
docker compose exec web bin/rails db:prepare
```

5. アプリにアクセスする
ブラウザで `http://localhost:3000` を開く

6. テスト・静的解析を実行する（任意）
```bash
docker compose exec web bundle exec rspec
docker compose exec web bundle exec rubocop
```

7. コンテナを停止する（任意）
```bash
docker compose down
```

### 5-3. 開発時の補助コマンド・確認先
- プロセス起動スクリプト: `bin/dev`（Procfile.dev 経由。Docker Compose とは別系統）
- 開発環境メール確認: `/letter_opener`（`letter_opener_web`）
- 通知バッチ手動確認: `docker compose exec web bundle exec rails notification:send_scheduled`

---

## 6. 工夫したポイント・検証
### 6-1. 検証の概要
- 検証時点：本リリース前（MVP実装直後）の状態で実施
  - 当時のUI・仕様：文字が小さく、ボタンに枠線なし／記録は200ml固定／カレンダー未実装（記録画面の1週間表とボタン色変化で確認）
- 詳細な検証結果:[Issue #68](https://github.com/aya-8-22/mizumo/issues/68) を参照
- 検証対象者：2名（60歳代、70歳代）
- 検証期間：2026年6月（2日間）
- 最大の気づき：
  - 「若者にとって当たり前のUIは、高齢者にとって高い壁になる」ことを実証ベースで把握
  - ログイン操作に4〜5分かかり、小さな文字やボタンの押しづらさが離脱に直結
  - 「ワンタイムURLによる自動ログイン」と「基本18px以上の文字・押しやすいボタン設計」を軸に改善した
- 画面調整: iPhone SE などの小型画面でレイアウト崩れや視認性低下が起きる場合はサイズ調整を実施

### 6-2. 仮説の検証結果
| 仮説 | 検証結果 | 判定 |
|------|---------|------|
| ①操作は直感的に行えるか | ログイン操作に4〜5分かかり、ボタンの押しづらさが指摘された | 課題あり |
| ②通知機能は継続に効果的か | 通知に気づき、水分摂取のきっかけになった | 有効 |
| ③UI/UXは身体的特徴に配慮できているか | 文字サイズが小さく、ボタンに枠線がないため押しづらかった | 課題あり |

### 6-3. 検証を受けた改善
| 課題 | 対応 |
| :--- | :--- |
| 文字が小さい | 基本の文字サイズを18px（`text-lg`）以上を目安に拡大（例外あり） |
| ボタンが押しづらい | ボタン間隔・影（`shadow-lg` 等）と高さを確保、枠線（`border-2`）は見出し線・カード枠・セレクト等に適用（ボタンは塗りつぶし優先） |
| ログインに4〜5分かかる | パスワード表示/非表示ボタンの追加、ワンタイムURLによる自動ログイン |

- ワンタイムトークン認証は実装済みで、セキュリティ強化とテスト拡充を進めている
- 詳細は [Issue #74](https://github.com/aya-8-22/mizumo/issues/74)(PR#180~182) を参照

### 6-4. 技術的な工夫・変遷
| 変更内容 | 理由 |
| :--- | :--- |
| Render無料DB → Neon（PostgreSQL） | 30日制限を避け、無期限で安定して運用するため |
| Sorcery → Devise | 保守停滞への懸念を解消し、安全性と拡張性を優先するため |
| SMTP → Resend の HTTP API | RenderのSMTPポート制限による送信トラブルを避け、到達率を確保するため |
| 独自ドメイン（`mizumo-app.com`）＋ Cloudflare ＋ Resend | SPF/DKIM/DMARC を設定し、メールの信頼性とブランディングを両立するため |

- 詳細は [docs/tech-decisions.md](docs/tech-decisions.md) を参照

### 6-5. 開発で最も苦労した点と学び
**背景**
問い合わせ画面のメール送信をきっかけに独自ドメインを導入。DNS設定、SPF/DKIM/DMARC、Renderのポート制限、SMTPからHTTP APIへの移行で、約1週間かかった

**乗り越え方と学び**
「通知が届かないことは高齢者の安否に直結する」という前提で、CloudflareとResendの仕様を検証し、配信基盤を整えた。動くコードだけでなく、運用・セキュリティ・障害耐性を含めた設計が大切だと学んだ

---

## 7. テスト・品質チェック
確認日: 2026年12月
- GitHub Actions（`.github/workflows/ci.yml`）で `push` 時に RSpec・RuboCop を自動実行（PostgreSQL 14 サービス・Tailwind CSS ビルド込み）
- 開発/ローカル環境でも静的解析・テスト・脆弱性監査を実施

| 項目 | 実行コマンド | 結果 | 備考 |
| :--- | :--- | :--- | :--- |
| コード規約（RuboCop） | `docker compose exec web bundle exec rubocop` | 82 files, 0 offenses | CI（`ci.yml`）でも自動実行・指摘なし |
| テスト（RSpec） | `docker compose exec web bundle exec rspec` | 53 examples, 0 failures | CI（`ci.yml`）でも自動実行・指摘なし |
| 脆弱性監査（bundle-audit） | `docker compose exec web bundle exec bundle-audit` | No vulnerabilities found | 開発/ローカル環境で実行・既知の脆弱性なし |

