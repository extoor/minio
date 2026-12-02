# MinIO server + mc built from source, laid out like upstream Dockerfile.release
# (same paths, env, entrypoint), so it is a drop-in replacement for quay.io/minio/minio and quay.io/minio/mc.
ARG GO_IMAGE=golang:1.23-alpine
ARG FINAL_BASE_IMAGE=registry.access.redhat.com/ubi9/ubi-micro:latest

FROM ${GO_IMAGE} AS build
ARG TARGETARCH
ARG MINIO_RELEASE
ARG MC_RELEASE
ENV CGO_ENABLED=0 GOPATH=/go
RUN apk add -U --no-cache ca-certificates git bash curl
WORKDIR /src

# RELEASE.2024-12-18T13-15-44Z -> 2024-12-18T13:15:44Z (the version string gen-ldflags.go expects)
RUN git clone -q --depth 1 --branch "${MINIO_RELEASE}" https://github.com/minio/minio.git minio && \
    cd minio && \
    v=$(echo "${MINIO_RELEASE}" | sed -E 's/^RELEASE\.([0-9-]+)T([0-9]+)-([0-9]+)-([0-9]+)Z$/\1T\2:\3:\4Z/') && \
    ldflags=$(MINIO_RELEASE=RELEASE go run buildscripts/gen-ldflags.go "$v") && \
    go build -tags kqueue -trimpath -ldflags "$ldflags" -o /go/bin/minio && \
    cp LICENSE CREDITS dockerscripts/docker-entrypoint.sh /src/

RUN git clone -q --depth 1 --branch "${MC_RELEASE}" https://github.com/minio/mc.git mc && \
    cd mc && \
    v=$(echo "${MC_RELEASE}" | sed -E 's/^RELEASE\.([0-9-]+)T([0-9]+)-([0-9]+)-([0-9]+)Z$/\1T\2:\3:\4Z/') && \
    ldflags=$(MC_RELEASE=RELEASE go run buildscripts/gen-ldflags.go "$v") && \
    go build -tags kqueue -trimpath -ldflags "$ldflags" -o /go/bin/mc

# static curl, as upstream (dockerscripts/download-static-curl.sh), pinned + sha256-checked
ARG STATIC_CURL_VERSION=v8.11.0
RUN case "$TARGETARCH" in arm64) a=aarch64 ;; *) a="$TARGETARCH" ;; esac && \
    base="https://github.com/moparisthebest/static-curl/releases/download/${STATIC_CURL_VERSION}" && \
    curl -f -L -s -q "$base/curl-$a" -o /tmp/curl-$a && \
    curl -f -L -s -q "$base/sha256sum.txt" -o /tmp/sha256sum.txt && \
    cd /tmp && grep "/curl-$a\$" sha256sum.txt | sed "s# \./# #" | sha256sum -c - && \
    install -m 0755 /tmp/curl-$a /go/bin/curl

FROM ${FINAL_BASE_IMAGE}
ARG MINIO_RELEASE
ARG MC_RELEASE
LABEL name="MinIO" version="${MINIO_RELEASE}" release="${MINIO_RELEASE}" mc.version="${MC_RELEASE}" \
      summary="MinIO server ${MINIO_RELEASE} + mc ${MC_RELEASE}, built from upstream source"

ENV MINIO_ACCESS_KEY_FILE=access_key \
    MINIO_SECRET_KEY_FILE=secret_key \
    MINIO_ROOT_USER_FILE=access_key \
    MINIO_ROOT_PASSWORD_FILE=secret_key \
    MINIO_KMS_SECRET_KEY_FILE=kms_master_key \
    MINIO_UPDATE_MINISIGN_PUBKEY="RWTx5Zr1tiHQLwG9keckT0c45M3AGeHD6IvimQHpyRywVWGbP1aVSGav" \
    MINIO_CONFIG_ENV_FILE=config.env \
    MC_CONFIG_DIR=/tmp/.mc

RUN chmod -R 777 /usr/bin
COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY --from=build /go/bin/minio /go/bin/mc /go/bin/curl /usr/bin/
COPY --from=build /src/LICENSE /src/CREDITS /licenses/
COPY --from=build /src/docker-entrypoint.sh /usr/bin/docker-entrypoint.sh

EXPOSE 9000
VOLUME ["/data"]
ENTRYPOINT ["/usr/bin/docker-entrypoint.sh"]
CMD ["minio"]
