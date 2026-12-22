#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../pro01-cleanup/versions.sh
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
ART_USER=${ART_USER:-admin}
ART_URL=${ART_URL:-http://localhost:8081/artifactory}
latest=$(versions | sed '/-checked$/d' | tail -n 1)
[[ -n $latest ]] || { echo "Нет доступных релизов" >&2; exit 1; }
echo "Последняя версия: $latest"

file="myapp-$latest.tar.gz"
tmp=$(mktemp -d .release.XXXXXXXX)
trap 'rm -rf -- "$tmp"' EXIT
curl -fsS -u "$ART_USER:$PASSWORD" -o "$tmp/$file" \
  "$ART_URL/myapp-local/myapp/$latest/$file"
tar -xzf "$tmp/$file" -C "$tmp" ./main.py ./VERSION
for f in main.py VERSION; do
  [[ -f $tmp/$f && ! -L $tmp/$f ]] || exit 1
done
[[ $(cat "$tmp/VERSION") == "$latest" ]] || { echo "Неверная версия архива" >&2; exit 1; }
mkdir -p deploy
mv "$tmp/main.py" "$tmp/VERSION" deploy/
echo "Развёрнута версия: $(cat deploy/VERSION)"
