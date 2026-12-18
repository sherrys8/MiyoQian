#!/usr/bin/env bash
# 服务器本地更新脚本：拉取 sherrys8 最新源码 → 本地增量构建镜像 → 重建容器
# 用法：bash docker/update.sh
# 自动选择 compose：组合栈（带 GeetestMYS）用 docker-compose.with-geetest.yml，否则用 docker-compose.yml
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "[1/3] 拉取最新源码…"
git fetch https://gh-proxy.com/https://github.com/sherrys8/MiyoQian.git master
git merge --ff-only FETCH_HEAD

cd "$ROOT/docker"
COMPOSE_FILE="docker-compose.yml"
GEETEST_DIR_REAL="${GEETEST_DIR:-../../GeetestMYS}"
if [ -f "docker-compose.with-geetest.yml" ] && [ -f ".env" ] && [ -d "$GEETEST_DIR_REAL" ]; then
  COMPOSE_FILE="docker-compose.with-geetest.yml"
fi

echo "[2/3] 使用 $COMPOSE_FILE 本地构建镜像并重建容器…"
export BUILD_COMMIT="$(git rev-parse HEAD)"
export BUILD_DATE="$(date -Iseconds)"
docker compose -f "$COMPOSE_FILE" up -d --build

echo "[3/3] 当前状态："
docker compose -f "$COMPOSE_FILE" ps
