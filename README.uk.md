# minio (зібраний з вихідного коду)

[English](README.md) | **Українська** | [Русский](README.ru.md)

Сервер MinIO **RELEASE.2024-12-18T13-15-44Z** + mc **RELEASE.2024-11-21T17-21-54Z**, зібрані з git-тегів upstream
для `linux/amd64` і `linux/arm64`, опубліковані як `ghcr.io/extoor/minio`.

Навіщо: MinIO перестав публікувати образи (`quay.io/minio/*` і `docker.io/minio/*` відповідають 401) і бінарники
(`dl.min.io` відповідає 410). Репозиторії upstream `minio/minio` і `minio/mc` заархівовані, але публічні.

Образ повторює `Dockerfile.release` upstream: `ubi9/ubi-micro`, `minio`, `mc` і статичний `curl` у `/usr/bin`,
те саме оточення, `docker-entrypoint.sh` і `CMD ["minio"]`, тож він замінює і `quay.io/minio/minio`, і
`quay.io/minio/mc` (`mcImage` Helm-чарта). Ліцензії: AGPL-3.0, `LICENSE`/`CREDITS` upstream у `/licenses`.

## Файли

| Файл | Що |
|---|---|
| `build.env` | теги upstream, образ Go, фінальний базовий образ |
| `Dockerfile` | клонує теги, збирає за допомогою `buildscripts/gen-ldflags.go` upstream (ті самі `-ldflags`, `-tags kqueue`, `CGO_ENABLED=0`) |
| `.github/workflows/image.yml` | нативні раннери amd64/arm64, push за digest, smoke-тест (`minio --version` / `mc --version` мають збігатися з `build.env`), мультиархітектурний маніфест |

## Реліз

Тег = тег образу: `<MINIO_RELEASE>-src`, перезбірка тих самих вихідних кодів отримує `-src-r2`, `-src-r3`…

```bash
git tag RELEASE.2024-12-18T13-15-44Z-src && git push origin RELEASE.2024-12-18T13-15-44Z-src
gh run watch -R extoor/minio
docker buildx imagetools inspect ghcr.io/extoor/minio:RELEASE.2024-12-18T13-15-44Z-src
```
