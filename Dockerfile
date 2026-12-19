ARG NODE_VERSION=26.13.0
FROM node:${NODE_VERSION}-bookworm-slim AS base

WORKDIR /app

# ソース管理・通信確認・編集用の基本ツールを追加する
RUN apt-get update \
    && apt-get install --yes --no-install-recommends \
    git \
    gh \
    curl \
    ca-certificates \
    vim \
    && rm -rf /var/lib/apt/lists/*

# マウント先ディレクトリがDockerによりroot所有で作成されるのを防ぐ
RUN chown node:node /app \
    && mkdir -p /home/node/.gemini /home/node/.config /home/node/.codex \
    && chown -R node:node /home/node/.gemini /home/node/.config /home/node/.codex

USER node

# フロントエンド開発・ブラウザ検証用の拡張イメージ
FROM base AS browser

USER root
ARG PLAYWRIGHT_VERSION=1.58.2
# node_modulesボリュームの影響を受けない場所にブラウザ検証環境を配置する
ENV PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH=/usr/bin/chromium
ENV PATH="/opt/playwright/node_modules/.bin:${PATH}"

RUN npm install --prefix /opt/playwright --save-exact "playwright@${PLAYWRIGHT_VERSION}" \
    && apt-get update \
    && apt-get install --yes --no-install-recommends \
    chromium \
    fonts-noto-cjk \
    python3 \
    python3-venv \
    && chmod -R a+rX /opt/playwright \
    && rm -rf /var/lib/apt/lists/*

USER node
