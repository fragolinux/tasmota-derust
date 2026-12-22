# The Home Assistant app. Built from the repository root:
#   docker build -f homeassistant/Dockerfile -t tasmota-derust-ha .
FROM rust:1-alpine AS build
RUN apk add --no-cache build-base
WORKDIR /src
COPY . .
RUN cargo build --locked --profile dist -p tasmota-derust-web

# Plain Alpine instead of Home Assistant's base image: the app needs a shell and jq, not its
# service manager and tools (and their vulnerabilities).
FROM alpine:3.24
ARG BUILD_VERSION=dev
RUN apk upgrade --no-cache && apk add --no-cache jq
COPY --from=build /src/target/dist/tasmota-derust-web /src/target/dist/tasmota-derust-web-rw /usr/bin/
COPY LICENSE-MIT LICENSE-APACHE /usr/share/licenses/tasmota-derust/
COPY --chmod=755 homeassistant/run.sh /run.sh
CMD ["/run.sh"]
LABEL \
  io.hass.type="app" \
  io.hass.arch="aarch64|amd64" \
  io.hass.version="${BUILD_VERSION}" \
  org.opencontainers.image.source="https://github.com/fragolinux/tasmota-derust" \
  org.opencontainers.image.licenses="MIT OR Apache-2.0"
