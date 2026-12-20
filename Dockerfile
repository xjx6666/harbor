FROM golang:1.25-alpine AS build
WORKDIR /src
COPY refresh/ ./
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags='-s -w' -o /refresh .

FROM alpine:3.20 AS fetch
RUN apk add --no-cache curl ca-certificates tar gzip \
 && curl -fsSL -o /tmp/core.gz https://github.com/MetaCubeX/mihomo/releases/download/v1.19.35/mihomo-linux-amd64-v1-v1.19.35.gz \
 && gunzip -c /tmp/core.gz > /core \
 && chmod +x /core

FROM alpine:3.20
RUN apk add --no-cache ca-certificates nginx
COPY rootfs/etc/app /etc/app
COPY rootfs/usr/local/bin/start.sh /usr/local/bin/start.sh
COPY --from=fetch /core /usr/local/bin/core
COPY --from=build /refresh /usr/local/bin/refresh
RUN chmod +x /usr/local/bin/start.sh /usr/local/bin/core /usr/local/bin/refresh \
 && mkdir -p /tmp/lists /etc/app/feed && chmod 777 /tmp/lists
ENV HOME=/tmp XDG_CONFIG_HOME=/tmp/.config XDG_DATA_HOME=/tmp/.local/share
EXPOSE 8080
USER 65534:65534
CMD ["/bin/sh", "/usr/local/bin/start.sh"]
