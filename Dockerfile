# syntax=docker/dockerfile:1

# ---- build ----
FROM golang:1.27-alpine AS build
WORKDIR /src

# Dependencies first so this layer is cached until go.mod/go.sum change.
COPY go.mod go.sum ./
RUN go mod download

COPY *.go ./
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/whoami .

# ---- runtime ----
# distroless/static: no shell or package manager; "nonroot" runs as UID 65532.
FROM gcr.io/distroless/static-debian12:nonroot

ARG VERSION=dev
LABEL org.opencontainers.image.source="https://github.com/kefoster951/foobar-api" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.licenses="Apache-2.0"

COPY --from=build /out/whoami /whoami

# The app reads its key pair from /cert/cert.pem and /cert/key.pem (mounted from a PVC).
# Default to an unprivileged port; the non-root user cannot bind :80 reliably.
EXPOSE 8443
USER nonroot:nonroot
ENTRYPOINT ["/whoami"]
CMD ["--port=8443"]
