#!/usr/bin/env bash
# checked-upload.sh — загрузка с проверкой контрольной суммы на приёме
set -euo pipefail
: "${PASSWORD:?Задайте PASSWORD для admin}"
file=myapp-1.0.1.tar.gz
if [[ -z ${SUM:-} ]]; then
  if command -v sha256sum >/dev/null; then
    SUM=$(sha256sum "$file")
  else
    SUM=$(shasum -a 256 "$file")
  fi
  SUM=${SUM%% *}
fi

curl -sS --fail-with-body -u "admin:$PASSWORD" \
  -H "X-Checksum-Sha256:$SUM" \
  -T "$file" \
  -w "\nHTTP %{http_code}\n" \
  http://localhost:8081/artifactory/myapp-local/myapp/1.0.1-checked/myapp-1.0.1.tar.gz
