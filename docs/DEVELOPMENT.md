# Rails版の開発手順

## このリポジトリについて

卒業制作の本体です。Ruby on Rails・PostgreSQL・Tailwind CSS・ERB + Hotwireを使用します。
Figma MakeのNext.js/Payload版は別の試作であり、このアプリからは使用しません。
現在は環境構築とトップページのみです。認証・種目検索・保存機能はまだ未実装です。
RubyとRailsの固定バージョンは `.ruby-version` と `Gemfile.lock` を参照してください。

## 必要なもの

- Git / VS Code
- Docker Desktop（WindowsはWSL 2バックエンド推奨）、またはDocker EngineとComposeプラグイン
- Docker Desktop/Engineを起動しておく

ホスト側のRuby・Rails・PostgreSQL・Node.jsのインストールは不要です。

## 初回起動

```bash
git clone https://github.com/maeshimark-lang/graduation-app.git
cd graduation-app
# PRのマージ前はRails追加ブランチへ切り替える
git switch feature/rails-setup
cp .env.example .env
docker compose build
docker compose run --rm web bin/rails db:prepare
docker compose up
```

http://localhost:3000 を開きます。
PowerShellでは `cp` の代わりに `Copy-Item .env.example .env` も利用できます。
PRのマージ後は `git switch main` と `git pull` で最新版を取得できます。

`.env`の接続情報はローカル開発専用です。本番で使わずGitHubへ登録しないでください。
DBデータは名前付きボリュームに保存します。DBのポートはホストへ公開していません。

## VS Codeでの編集

```bash
code .
```

| ファイル | 編集内容 |
| --- | --- |
| app/views/static_pages/top.html.erb | トップページ |
| app/views/layouts/application.html.erb | 共通レイアウト |
| config/routes.rb | URLとコントローラーの対応 |
| app/controllers/static_pages_controller.rb | トップページの処理 |
| app/assets/tailwind/application.css | Tailwindの入口 |
| config/database.yml | DB接続 |

編集内容はbind mountでコンテナに反映されます。Tailwindはbin/dev内で監視・再ビルドします。
Gemfileを変更した場合は `docker compose build` して再起動してください。

## よく使うコマンド

```bash
# 2回目以降の起動
docker compose up

# 終了（DBは残る）
docker compose down

# コンソール
docker compose run --rm web bin/rails console

# DB変更
docker compose run --rm web bin/rails db:migrate

# テスト
docker compose run --rm -e RAILS_ENV=test web bin/rails tailwindcss:build db:prepare test

# Rubyの静的検査
docker compose run --rm web bin/rubocop

# セキュリティ静的検査
docker compose run --rm web bin/brakeman --no-pager
```

`docker compose down -v` はDBを消すため、通常の終了では使わないでください。
3000番が使用中ならcompose.ymlのportsを `3001:3000` に変更し、localhost:3001を開きます。

## GitHubへ変更を送る

```bash
git switch main
git pull
git switch -c feature/top-page
# 編集後に差分と秘密情報の混入を確認
git status
git diff
git add app/views/static_pages/top.html.erb
git commit -m "トップページの説明文を調整"
git push -u origin feature/top-page
```

GitHubでPull Requestを作成しCIを確認してからmainへ取り込みます。
PRのマージ前に続きの作業をする場合は、Rails追加ブランチを起点にしてください。
GitHubのファイル画面の鉛筆ボタンでも編集できますが、動作確認はローカルかRenderで行います。

## MVPの開発順

1. 環境構築とRenderへの初回デプロイ
2. 部位・種目・理由・注意点・出典のモデル設計
3. 胸・背中・脚に各3種目、計9種目を登録
4. 部位別一覧・種目詳細
5. 今日のメニュー選択（登録なしで利用）
6. テスト・MVP公開
7. 本リリースで認証・アカウント設定・お気に入り・記録保存

初期のcredentialsと秘密鍵は共有していません。将来必要になったら
`docker compose run --rm web bin/rails credentials:edit` で作成し、鍵は安全に管理してください。

## GitHub Actionsの有効化（任意）

このPRを作成したGitHub連携にはワークフローの作成権限がないため、
CI設定は `docs/ci.yml.example` にサンプルとして置いています。自動CIは未設定です。
有効化する場合は、権限のあるご自身のローカル環境で次を実行し、別PRにしてください。

```bash
mkdir -p .github/workflows
cp docs/ci.yml.example .github/workflows/ci.yml
git add .github/workflows/ci.yml
git commit -m "GitHub Actionsでテストと静的検査を実行"
git push
```

自動CIを有効化するまでは、本書のテスト・静的検査を手動で実行してください。

## 種目・保存済み一覧を使う

既存の開発DBを更新します。DBを消す必要はありません。

```bash
docker compose run --rm web bin/rails db:migrate db:seed
```

`db:seed` は既存の保存を消さず、9種目を同じ識別子で更新します。解説の元データは `db/data/exercises.yml` です。

## 種目検索とアカウント保存

更新後に `docker compose build web` と `docker compose run --rm web bin/rails db:migrate db:seed` を実行してください。種目一覧・詳細は登録不要です。難易度はこの辞書での目安です。保存にはRails版のアカウント登録とログインが必要です。同じアプリ・DBに接続する端末で同じアカウントにログインすると、同じ一覧を確認できます。旧ブラウザ単位の保存データは消さずに残しますが、アカウントには引き継がれません。Figma試作のアカウントとは別です。

## RSpec・FactoryBot・カバレッジ・N+1検知

```bash
docker compose build web
docker compose run --rm -e RAILS_ENV=test web bin/rails db:prepare tailwindcss:build
docker compose run --rm web bundle exec rspec
```

`spec/factories/users.rb` のユーザーFactoryは、RSpecで `build(:user)`、`create(:user)` として使えます。実行後は `coverage/index.html` をブラウザで開くと、Railsコードの行・分岐カバレッジと未実行箇所を確認できます。`coverage/` はGit管理外で、この結果にMinitestの実行分は含まれません。

Bulletは開発環境の `log/bullet.log` とRailsログにN+1等を記録し、テスト環境では検知するとテストを失敗させます。種目一覧・検索・複数件の保存済みをリクエストスペックで確認します。保存済みは `Bookmark.for_display` の `includes(:exercise)` で先読みしています。既存のMinitestも `bin/rails test` で実行できます。

## GitHub Actions・公開ページ

`.github/workflows/ci.yml` はmainへのpushとPull Requestで、RSpec、Minitest、Tailwindビルド、RuboCop、Brakeman、依存関係監査を実行します。RSpecのカバレッジレポートはActionsのArtifactsから取得できます。

公開URLは https://graduation-app-1.onrender.com です。OGPはトップページの写真を使用する静的設定です。利用規約は `/terms`、プライバシーポリシーは `/privacy` からログインせずに確認できます。
