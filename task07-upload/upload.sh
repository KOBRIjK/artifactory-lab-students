#!/usr/bin/env bash
# upload.sh — публикация готового архива в Artifactory
set -euo pipefail
: "${PASSWORD:?Задайте PASSWORD для admin}"
VERSION="1.0.0"

curl -fsS -u "admin:$PASSWORD" -T myapp-$VERSION.tar.gz \
  http://localhost:8081/artifactory/myapp-local/myapp/$VERSION/myapp-$VERSION.tar.gz
