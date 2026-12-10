FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:373193bcdbf03ded14f4fce730caddd5fd877bebf719d7829c50a75589e45c8d AS dev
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
