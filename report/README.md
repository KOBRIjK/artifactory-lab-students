# ДЗ 1. Публикация и проверка артефактов в JFrog Artifactory

Для приложения `myapp` собраны версии 1.0.0 и 1.0.1. После скачивания первой версии её SHA-256 совпал с ответом сервера. При повторной загрузке второй версии с неверной суммой сервер вернул HTTP 409.

## 01. Запуск стенда

PostgreSQL и Artifactory OSS запущены через Docker Compose. Для локального запуска порты 8081 и 8082 привязаны к 127.0.0.1.

`docker compose ps`

```
NAME                   IMAGE                                                   COMMAND                  SERVICE       CREATED         STATUS                   PORTS
artifactory            releases-docker.jfrog.io/jfrog/artifactory-oss:latest   "/usr/local/bin/fips…"   artifactory   5 minutes ago   Up 5 minutes (healthy)   127.0.0.1:8081-8082->8081-8082/tcp
artifactory-postgres   postgres:16-alpine                                      "docker-entrypoint.s…"   postgres      5 minutes ago   Up 5 minutes (healthy)   5432/tcp
```

## 02. Готовность сервисов

`GET /router/api/v1/system/health` и `GET /ui/` на порту 8082

```
{
	"router": {
		"node_id": "9eadc98f1d1c",
		"state": "HEALTHY",
		"message": "OK",
		"required_service_types": [
			"jfrt",
			"jfac",
			"jfmd",
			"jffe",
			"jfob",
			"jfcfg",
			"jfevt",
			"jftpl",
			"jfbus"
		]
	},
	"services": [
		{
			"service_id": "jfac@01mafcfjr2f24017yn01vf18js",
			"node_id": "9eadc98f1d1c",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jfbus@01mafcfe8gr3cx1fbet2pn1t0z",
			"node_id": "9eadc98f1d1c",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jfcfg@01mafcfjr2f24017yn01vf18js",
			"node_id": "9eadc98f1d1c",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jfevt@01mafcfjr2f24017yn01vf18js",
			"node_id": "9eadc98f1d1c",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jffe@01mafcfjr2f24017yn01vf18js",
			"node_id": "9eadc98f1d1c",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jfmd@01mafcfjrbx80xe9634wb5dpff",
			"node_id": "9eadc98f1d1c",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jfob@01mafcfe8gr3cx1fbet2pn1t0z",
			"node_id": "9eadc98f1d1c",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jfrt@01mafcfpe6j6h30n9ch09k17xd",
			"node_id": "9eadc98f1d1c",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jftpl@0000",
			"node_id": "9eadc98f1d1c",
			"state": "HEALTHY",
			"message": "OK"
		}
	]
}
HTTP 200
UI HTTP 200
```

## 03. Первый вход

После входа под `admin` и смены пароля открылся главный экран.

![Главный экран JFrog](03.png)

## 04. Локальный репозиторий

В интерфейсе создан репозиторий `myapp-local` типа Generic.

![Список локальных репозиториев](04.png)

## 05. Список репозиториев через REST API

`GET /artifactory/api/repositories`

```json
[ {
  "key" : "example-repo-local",
  "description" : "Example artifactory repository",
  "type" : "LOCAL",
  "url" : "http://localhost:8081/artifactory/example-repo-local",
  "packageType" : "Generic"
}, {
  "key" : "myapp-local",
  "description" : "",
  "type" : "LOCAL",
  "url" : "http://localhost:8081/artifactory/myapp-local",
  "packageType" : "Generic"
} ]
```

## 06. Сборка myapp 1.0.0

```bash
mkdir -p myapp
echo "print('hello from myapp')" > myapp/main.py
echo "1.0.0" > myapp/VERSION
tar -czf myapp-1.0.0.tar.gz -C myapp .
tar -tzf myapp-1.0.0.tar.gz
```

```
./
./main.py
./VERSION
```

## 07. Публикация архива

[upload.sh](../task07-upload/upload.sh) запускается из папки задания рядом с архивом. Для всех трёх скриптов пароль вводится один раз в текущей сессии Bash.

```bash
read -rs -p 'Пароль admin ' PASSWORD
export PASSWORD
bash upload.sh
```

```json
{
  "repo" : "myapp-local",
  "path" : "/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "created" : "2026-12-22T17:27:03.363Z",
  "createdBy" : "admin",
  "downloadUri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "mimeType" : "application/x-gzip",
  "size" : "210",
  "checksums" : {
    "sha1" : "e83584b49a22d72fede2a0ebba24762215d76bdf",
    "md5" : "edf46fe15e870ecda249ce31bfb87e20",
    "sha256" : "4cd01b7e42b7a5ac0061a43a14dc5b906e41d759ee75c0e78542497d1cba71c6"
  },
  "originalChecksums" : {
    "sha256" : "4cd01b7e42b7a5ac0061a43a14dc5b906e41d759ee75c0e78542497d1cba71c6"
  },
  "uri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz"
}
```

## 08. Контрольные суммы в интерфейсе

SHA-256 в карточке файла совпадает с полем `checksums.sha256` из задания 07.

![Карточка myapp 1.0.0 и контрольные суммы](08.png)

## 09. Скачивание

Вывод `ls -la myapp-1.0.0.tar.gz` и `tar -tzf myapp-1.0.0.tar.gz` после скачивания в отдельный каталог

```
-rw-r--r-- 1 ibisk 197609 210 Dec 22 20:27 myapp-1.0.0.tar.gz
./
./main.py
./VERSION
```

## 10. Проверка целостности

| Источник | SHA-256 |
|---|---|
| Скачанный архив | `4cd01b7e42b7a5ac0061a43a14dc5b906e41d759ee75c0e78542497d1cba71c6` |
| Storage API | `4cd01b7e42b7a5ac0061a43a14dc5b906e41d759ee75c0e78542497d1cba71c6` |
| После добавления строки «кусок мусора» | `40e94bd9b0dceb454f8db844f951990f9445f672652c30eb11dce9325bbba906` |
| Повторное скачивание | `4cd01b7e42b7a5ac0061a43a14dc5b906e41d759ee75c0e78542497d1cba71c6` |

После повторного скачивания `cmp` подтвердил побайтовое совпадение с исходным архивом. [Вывод команд](10.txt)

## 11. Новая версия

В `main.py` изменено приветствие на `hello from myapp v1.0.1`, в `VERSION` записано `1.0.1`. [Новый архив опубликован](11.json) в отдельном каталоге. Обе версии доступны одновременно.

![Дерево версий myapp](11.png)

## 12. Метаданные файла

`GET /artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz` · [Содержимое родительского каталога](12-folder.json)

```json
{
  "repo" : "myapp-local",
  "path" : "/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "created" : "2026-12-22T17:27:03.363Z",
  "createdBy" : "admin",
  "lastModified" : "2026-12-22T17:27:03.363Z",
  "modifiedBy" : "admin",
  "lastUpdated" : "2026-12-22T17:27:03.410Z",
  "downloadUri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "mimeType" : "application/x-gzip",
  "size" : "210",
  "checksums" : {
    "sha1" : "e83584b49a22d72fede2a0ebba24762215d76bdf",
    "md5" : "edf46fe15e870ecda249ce31bfb87e20",
    "sha256" : "4cd01b7e42b7a5ac0061a43a14dc5b906e41d759ee75c0e78542497d1cba71c6"
  },
  "originalChecksums" : {
    "sha256" : "4cd01b7e42b7a5ac0061a43a14dc5b906e41d759ee75c0e78542497d1cba71c6"
  },
  "uri" : "http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz"
}
```

## 13. Извлечение SHA-256

[info.sh](../task13-pipe/info.sh) оставляет значение поля `sha256` и удаляет повторы.

```bash
curl -fsS -u "admin:$PASSWORD" \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz \
  | grep '"sha256"' | cut -d'"' -f4 | sort -u
```

```
4cd01b7e42b7a5ac0061a43a14dc5b906e41d759ee75c0e78542497d1cba71c6
```

## 14. Проверка при загрузке

[checked-upload.sh](../task14-checksum/checked-upload.sh) вычисляет SHA-256 архива и передаёт его в заголовке `X-Checksum-Sha256`.

| Команда | Ответ |
|---|---|
| `bash checked-upload.sh` | [201 Created](14-good.txt) |
| `SUM=0000 bash checked-upload.sh` | [409 Conflict](14-bad.txt) |

После отказа [сумма на сервере](14-after.txt) осталась равной `3be5c63a060ee06e2db3e3063ecba2b0accbf95cdd670d4508004f2c56479584`.

## 15. Поиск версии 1.0.0 через AQL

[Поиск по имени myapp*](15-all.json) вернул 3 файла. [Запрос по пути](../task15-aql/version.aql) оставил один результат.

```bash
curl -fsS -u "admin:$PASSWORD" -H "Content-Type: text/plain" --data-binary @version.aql http://localhost:8081/artifactory/api/search/aql
```

```
items.find({"repo": "myapp-local", "path": {"$match": "myapp/1.0.0*"}})
```

```json
{
"results" : [ {
  "repo" : "myapp-local",
  "path" : "myapp/1.0.0",
  "name" : "myapp-1.0.0.tar.gz",
  "type" : "file",
  "size" : 210,
  "created" : "2026-12-22T17:27:03.363Z",
  "created_by" : "admin",
  "modified" : "2026-12-22T17:27:03.363Z",
  "modified_by" : "admin",
  "updated" : "2026-12-22T17:27:03.410Z"
} ],
"range" : {
  "start_pos" : 0,
  "end_pos" : 1,
  "total" : 1
}
}
```
