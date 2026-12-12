FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:116c17d8c68fa18fe4d06e6701246279c4640780f2b45d91282fa33b3bc8e3b1 AS dev
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download

FROM dev AS build
COPY main.go .
ARG TARGETOS TARGETARCH TARGETVARIANT
RUN --mount=type=cache,target=/root/.cache/go-build \
    CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH GOARM=${TARGETVARIANT#v} \
    go build -trimpath -ldflags="-s -w" -o /whattocommit .

FROM scratch
WORKDIR /app
COPY --from=build /whattocommit /app/
COPY commit_messages.txt .
USER 65534:65534
EXPOSE 8080
ENTRYPOINT ["/app/whattocommit"]
