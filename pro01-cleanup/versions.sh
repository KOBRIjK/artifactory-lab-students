# Общий список каталогов релизов. Служебные пути не удаляем.
versions() {
  curl -fsS -u "$ART_USER:$PASSWORD" "$ART_URL/api/storage/myapp-local/myapp/" |
    python -c '
import json, re, sys
for item in json.load(sys.stdin)["children"]:
    if item["folder"] and re.fullmatch(r"/[0-9]+\.[0-9]+\.[0-9]+(-checked)?", item["uri"]):
        print(item["uri"][1:])
' | tr -d '\r' | sort -V
}
