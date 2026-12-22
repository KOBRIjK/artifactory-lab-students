#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
VERSION="${1:?Использование: ./publish.sh <версия>}"
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
ART_USER=${ART_USER:-admin}
ART_URL=${ART_URL:-http://localhost:8081/artifactory}
if [[ ! $VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+$ || ! -f myapp/main.py || ! -f myapp/VERSION ]] ||
   [[ $(cat myapp/VERSION) != "$VERSION" ]]; then
  echo "Нет исходников myapp для версии $VERSION. Проверьте myapp/VERSION." >&2
  exit 1
fi
file="myapp-$VERSION.tar.gz"
path="myapp-local/myapp/$VERSION/$file"
tar -czf "$file" -C myapp .
hash=$(sha256sum "$file" | cut -d' ' -f1)
code=$(curl -sS -u "$ART_USER:$PASSWORD" -o /dev/null -w '%{http_code}' \
  -H "X-Checksum-Sha256: $hash" -T "$file" "$ART_URL/$path")
if [[ $code != 201 ]]; then
  echo "Ошибка публикации: HTTP $code" >&2
  exit 1
fi
remote=$(curl -fsS -u "$ART_USER:$PASSWORD" "$ART_URL/$path" | sha256sum | cut -d' ' -f1)
if [[ $remote != "$hash" ]]; then
  echo "SHA-256 скачанного архива не совпадает" >&2
  exit 1
fi
echo "Опубликовано: $path (HTTP $code)"
echo "SHA-256 после скачивания совпал: $hash"
