# minio (собран из исходников)

[English](README.md) | [Українська](README.uk.md) | **Русский**

Сервер MinIO **RELEASE.2024-12-18T13-15-44Z** + mc **RELEASE.2024-11-21T17-21-54Z**, собранные из git-тегов upstream
для `linux/amd64` и `linux/arm64`, опубликованы как `ghcr.io/extoor/minio`.

Зачем: MinIO перестал публиковать образы (`quay.io/minio/*` и `docker.io/minio/*` отвечают 401) и бинарники
(`dl.min.io` отвечает 410). Репозитории upstream `minio/minio` и `minio/mc` заархивированы, но публичны.

Образ повторяет `Dockerfile.release` upstream: `ubi9/ubi-micro`, `minio`, `mc` и статический `curl` в `/usr/bin`,
то же окружение, `docker-entrypoint.sh` и `CMD ["minio"]`, поэтому он заменяет и `quay.io/minio/minio`, и
`quay.io/minio/mc` (`mcImage` Helm-чарта). Лицензии: AGPL-3.0, `LICENSE`/`CREDITS` upstream в `/licenses`.

## Файлы

| Файл | Что |
|---|---|
| `build.env` | теги upstream, образ Go, финальный базовый образ |
| `Dockerfile` | клонирует теги, собирает с помощью `buildscripts/gen-ldflags.go` upstream (те же `-ldflags`, `-tags kqueue`, `CGO_ENABLED=0`) |
| `.github/workflows/image.yml` | нативные раннеры amd64/arm64, push по digest, smoke-тест (`minio --version` / `mc --version` должны совпадать с `build.env`), мультиархитектурный манифест |

## Релиз

Тег = тег образа: `<MINIO_RELEASE>-src`, пересборка тех же исходников получает `-src-r2`, `-src-r3`…

```bash
git tag RELEASE.2024-12-18T13-15-44Z-src && git push origin RELEASE.2024-12-18T13-15-44Z-src
gh run watch -R extoor/minio
docker buildx imagetools inspect ghcr.io/extoor/minio:RELEASE.2024-12-18T13-15-44Z-src
```
