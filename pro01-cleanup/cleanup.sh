#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ./versions.sh
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
ART_USER=${ART_USER:-admin}
ART_URL=${ART_URL:-http://localhost:8081/artifactory}
KEEP=2

list=$(versions)
total=$(printf '%s\n' "$list" | awk 'NF {n++} END {print n+0}')
echo "Найдено версий: $total, оставляем последние $KEEP"
if (( total <= KEEP )); then exit 0; fi

while read -r v; do
  curl -fsS -u "$ART_USER:$PASSWORD" -X DELETE -o /dev/null \
    "$ART_URL/myapp-local/myapp/$v/"
  echo "Удалено: $v"
done < <(head -n "$((total - KEEP))" <<< "$list")
