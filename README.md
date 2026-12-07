# minio (built from source)

**English** | [Українська](README.uk.md) | [Русский](README.ru.md)

MinIO server **RELEASE.2024-12-18T13-15-44Z** + mc **RELEASE.2024-11-21T17-21-54Z**, built from the upstream git
tags for `linux/amd64` and `linux/arm64`, published as `ghcr.io/extoor/minio`.

Why: MinIO stopped publishing images (`quay.io/minio/*` and `docker.io/minio/*` answer 401) and binaries
(`dl.min.io` answers 410). The upstream repositories `minio/minio` and `minio/mc` are archived but public.

The image follows upstream `Dockerfile.release`: `ubi9/ubi-micro`, `minio`, `mc` and a static `curl` in `/usr/bin`,
the same env, `docker-entrypoint.sh` and `CMD ["minio"]`, so it replaces both `quay.io/minio/minio` and
`quay.io/minio/mc` (the Helm chart's `mcImage`). Licenses: AGPL-3.0, upstream `LICENSE`/`CREDITS` in `/licenses`.

## Files

| File | What |
|---|---|
| `build.env` | upstream tags, Go image, final base image |
| `Dockerfile` | clones the tags, builds with upstream `buildscripts/gen-ldflags.go` (same `-ldflags`, `-tags kqueue`, `CGO_ENABLED=0`) |
| `.github/workflows/image.yml` | native amd64/arm64 runners, push by digest, smoke test (`minio --version` / `mc --version` must match `build.env`), multi-arch manifest |

## Release

Tag = image tag: `<MINIO_RELEASE>-src`, a rebuild of the same sources gets `-src-r2`, `-src-r3`…

```bash
git tag RELEASE.2024-12-18T13-15-44Z-src && git push origin RELEASE.2024-12-18T13-15-44Z-src
gh run watch -R extoor/minio
docker buildx imagetools inspect ghcr.io/extoor/minio:RELEASE.2024-12-18T13-15-44Z-src
```
