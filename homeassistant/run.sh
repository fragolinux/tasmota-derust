#!/bin/sh
# Turns the app's options into the DERUST_* variables of the web server.
set -eu

export DERUST_INGRESS=1
export DERUST_NO_BROWSER=1
export DERUST_WEB_HTTPS=0
export DERUST_LISTEN=0.0.0.0:8099
# Settings, console history and firmware sources survive updates.
export XDG_CONFIG_HOME=/data/config
export XDG_CACHE_HOME=/data/cache

# An option's value (a list: one item per line), empty when it is not set.
option() {
    jq -r --arg k "$1" '.[$k] | if . == null then empty elif type == "array" then .[] else . end' \
        /data/options.json
}

# The answer of the Supervisor's API, empty when it refuses.
supervisor() {
    wget -q -T 10 -O - --header "Authorization: Bearer ${SUPERVISOR_TOKEN:-}" \
        "http://supervisor$1" 2>/dev/null || true
}

# The home network: the container only sees Home Assistant's internal one.
address=$(supervisor /network/info | jq -r \
    '[.data.interfaces[]? | select(.primary) | .ipv4.address[0]? // empty][0] // empty')
host_ip=${address%/*}
case "$address" in
*/*)
    bits=${address#*/}
    # The search takes at most a /22.
    if [ "$bits" -lt 22 ]; then bits=24; fi
    export DERUST_SEARCH_RANGE="$host_ip/$bits"
    ;;
esac

DERUST_MQTT_HOST=$(option mqtt_host)
if [ -n "$DERUST_MQTT_HOST" ]; then
    DERUST_MQTT_PORT=$(option mqtt_port)
    DERUST_MQTT_USER=$(option mqtt_user)
    DERUST_MQTT_PASSWORD=$(option mqtt_password)
else
    service=$(supervisor /services/mqtt)
    field() { printf '%s' "$service" | jq -r --arg k "$1" '.data[$k] // empty'; }
    DERUST_MQTT_HOST=$(field host)
    DERUST_MQTT_PORT=$(field port)
    DERUST_MQTT_USER=$(field username)
    DERUST_MQTT_PASSWORD=$(field password)
    # That name only exists inside Home Assistant: devices need the machine's address.
    export DERUST_DEVICE_MQTT_HOST="$host_ip"
fi
if [ -z "$DERUST_MQTT_HOST" ]; then
    echo "No MQTT broker: install the Mosquitto broker app, or set the MQTT broker in the Configuration tab." >&2
    exit 1
fi
export DERUST_MQTT_HOST DERUST_MQTT_PORT DERUST_MQTT_USER DERUST_MQTT_PASSWORD

DERUST_MQTT_PATTERNS=$(option mqtt_patterns)
DERUST_MQTT_DEVICES=$(option mqtt_devices)
export DERUST_MQTT_PATTERNS DERUST_MQTT_DEVICES

# Read-only unless the option is there and off.
if [ "$(option read_only)" = false ]; then
    exec tasmota-derust-web-rw
fi
exec tasmota-derust-web
