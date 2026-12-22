#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
VERSION="${1:?Использование: ./pipeline.sh <версия>}"

echo "=== Этап 1: публикация $VERSION ==="
bash ../pro02-publish/publish.sh "$VERSION"
echo "=== Этап 2: деплой ==="
bash ../pro03-deploy/deploy.sh
echo "=== Этап 3: проверка ==="
ACTUAL=$(cat ../pro03-deploy/deploy/VERSION)
if [[ "$ACTUAL" != "$VERSION" ]]; then
  echo "Ожидалась версия $VERSION, развёрнута $ACTUAL" >&2
  exit 1
fi
echo "В продуктиве версия $ACTUAL"
