# dev-base

個人開発プロジェクトで共通利用する Dev Container 用ベースイメージを管理するリポジトリです。  
GitHub Actions から GitHub Container Registry（GHCR）へビルド・公開します。

## 提供イメージ

| バリアント | ターゲット | タグ例 | 主な内容 |
| --- | --- | --- | --- |
| 軽量版 | `base` | `ghcr.io/<owner>/dev-base:1.0.0` / `latest` | Node.js、git、gh、curl、ca-certificates、vim、`node` ユーザー配下のマウント先事前作成 |
| ブラウザ検証版 | `browser` | `ghcr.io/<owner>/dev-base:1.0.0-browser` / `latest-browser` | 軽量版 + Playwright（`/opt/playwright`）+ Chromium + 日本語フォント + Python3 |

認証情報や設定履歴はイメージに含めません。利用プロジェクト側の `compose.override.yaml` などでボリュームマウントします。

## 公開手順

`vX.Y.Z` 形式のタグを push すると、`.github/workflows/publish.yml` が `base` と `browser` の両方を GHCR へ公開します。

```bash
git tag v1.0.0
git push origin v1.0.0
```

手動で公開する場合は GitHub Actions の `Publish dev-base images` から `workflow_dispatch` を実行します。

## バージョン指定（ビルド引数）

`Dockerfile` のデフォルト値を変更するか、ローカルビルド時に `--build-arg` で指定できます。

- `NODE_VERSION`（デフォルト: `26.13.0`）
- `PLAYWRIGHT_VERSION`（デフォルト: `1.58.2`）

```bash
docker build --target base -t dev-base:local .
docker build --target browser -t dev-base:local-browser .
```

## 更新フロー

1. `Dockerfile` を更新し、PR 経由で `main` に取り込む
2. 新しいタグ（例: `v1.1.0`）を push して公開する
3. 各プロジェクトの `Dockerfile` の `FROM` タグを更新し、コンテナを再ビルドする
