#!/usr/bin/with-contenv bashio
# shellcheck shell=bash
# Turns the app's options into the DERUST_* variables of the web server.

export DERUST_INGRESS=1
export DERUST_NO_BROWSER=1
export DERUST_WEB_HTTPS=0
export DERUST_LISTEN=0.0.0.0:8099
# Settings, console history and firmware sources survive updates.
export XDG_CONFIG_HOME=/data/config
export XDG_CACHE_HOME=/data/cache

# An option's value, empty when it is not set (bashio::config says "null").
option() {
    if bashio::config.has_value "$1"; then bashio::config "$1"; fi
}

# The home network: the container only sees Home Assistant's internal one.
address=$(bashio::api.supervisor GET /network/info false \
    '[.interfaces[] | select(.primary) | .ipv4.address[0] // empty][0] // empty' || true)
host_ip=${address%/*}
if [[ "${address}" == */* ]]; then
    bits=${address#*/}
    # The search takes at most a /22.
    if ((bits < 22)); then bits=24; fi
    export DERUST_SEARCH_RANGE="${host_ip}/${bits}"
fi

if bashio::config.has_value 'mqtt_host'; then
    DERUST_MQTT_HOST=$(option mqtt_host)
    DERUST_MQTT_PORT=$(option mqtt_port)
    DERUST_MQTT_USER=$(option mqtt_user)
    DERUST_MQTT_PASSWORD=$(option mqtt_password)
elif bashio::services.available 'mqtt'; then
    DERUST_MQTT_HOST=$(bashio::services 'mqtt' 'host')
    DERUST_MQTT_PORT=$(bashio::services 'mqtt' 'port')
    DERUST_MQTT_USER=$(bashio::services 'mqtt' 'username')
    DERUST_MQTT_PASSWORD=$(bashio::services 'mqtt' 'password')
    # That name only exists inside Home Assistant: devices need the machine's address.
    export DERUST_DEVICE_MQTT_HOST="${host_ip}"
else
    bashio::exit.nok "No MQTT broker: install the Mosquitto broker app, or set mqtt_host in the Configuration tab."
fi
export DERUST_MQTT_HOST DERUST_MQTT_PORT DERUST_MQTT_USER DERUST_MQTT_PASSWORD

DERUST_MQTT_PATTERNS=$(option mqtt_patterns)
DERUST_MQTT_DEVICES=$(option mqtt_devices)
export DERUST_MQTT_PATTERNS DERUST_MQTT_DEVICES

if bashio::config.false 'read_only'; then
    exec tasmota-derust-web-rw
fi
exec tasmota-derust-web
