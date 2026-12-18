#!/usr/bin/env bash
# 服务器本地更新脚本：拉取 sherrys8 最新源码 → 本地增量构建镜像 → 重建容器
# 用法：bash docker/update.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "[1/3] 拉取最新源码…"
git fetch https://gh-proxy.com/https://github.com/sherrys8/MiyoQian.git master
git merge --ff-only FETCH_HEAD

echo "[2/3] 本地构建镜像并重建容器…"
export BUILD_COMMIT="$(git rev-parse HEAD)"
export BUILD_DATE="$(date -Iseconds)"
cd "$ROOT/docker"
docker compose -f docker-compose.with-geetest.yml up -d --build

echo "[3/3] 当前状态："
docker compose -f docker-compose.with-geetest.yml ps
