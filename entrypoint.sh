#!/bin/sh
set -eu

: "${MOSQUITTO_USERNAME:?Falta MOSQUITTO_USERNAME}"
: "${MOSQUITTO_PASSWORD:?Falta MOSQUITTO_PASSWORD}"
: "${MQTT_SERVER_CRT_B64:?Falta MQTT_SERVER_CRT_B64}"
: "${MQTT_SERVER_KEY_B64:?Falta MQTT_SERVER_KEY_B64}"

CERTS=/mosquitto/certs
PWFILE=/mosquitto/config/password_file

umask 077
mkdir -p "$CERTS" /mosquitto/data
printf '%s' "$MQTT_SERVER_CRT_B64" | base64 -d > "$CERTS/server.crt"
printf '%s' "$MQTT_SERVER_KEY_B64" | base64 -d > "$CERTS/server.key"

rm -f "$PWFILE"
mosquitto_passwd -b -c "$PWFILE" \
  "$MOSQUITTO_USERNAME" "$MOSQUITTO_PASSWORD"

chown -R mosquitto:mosquitto "$CERTS" "$PWFILE" /mosquitto/data

exec "$@"
