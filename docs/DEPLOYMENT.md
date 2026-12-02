# Renderへのデプロイ

このPRをマージするだけでは公開されません。Render側のサービス・DB設定が別途必要です。
料金・無料枠の有効期限・制限は、作成前に最新の条件を確認してください。

1. RenderでPostgreSQLを作成する。
2. 同じリージョンにGitHubのmainを接続したWeb Serviceを作成する。
3. RuntimeはRubyを選ぶ（ローカル用compose.ymlは使わない）。
4. Build Command: `bin/render-build`
5. Start Command: `bundle exec puma -C config/puma.rb`
6. Health Check Path: `/up`
7. 環境変数をRenderのダッシュボードで設定する。

| 変数 | 設定内容 |
| --- | --- |
| RAILS_ENV | production |
| DATABASE_URL | Render PostgreSQLのInternal Database URL |
| SECRET_KEY_BASE | `docker compose run --rm web bin/rails secret` で生成した値 |

秘密情報はソースコード・README・Issue・チャットへ貼り付けないでください。
credentials未使用の初期段階ではRAILS_MASTER_KEYは不要です。
将来credentialsを導入したら対応する鍵をRenderで安全に設定してください。

`bin/render-build`は小規模MVPの初回構築向けにDB準備も実行します。
将来の複数インスタンス運用では、DBマイグレーションを単一のpre-deployジョブへ分離してください。

## 公開後の確認

- `/`でトップページが表示される。
- `/up`が200を返す。
- Tailwindのスタイルが適用される。
- 本番ログにDB接続エラーがない。
- 種目実装後、本番DBから一覧・詳細を取得できる。

画像アップロードはまだ未実装です。導入時には永続ストレージを設計し、Renderの一時ディスクへ保存しないでください。
