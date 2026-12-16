#!/bin/sh

# Shutdown on error
set -eu

if [ -z "${MOSQUITTO_USERNAME:-}" ] || [ -z "${MOSQUITTO_PASSWORD:-}" ]; then
  echo "ERROR: MOSQUITTO_USERNAME y MOSQUITTO_PASSWORD son obligatorias."
  exit 1
fi
if [ -z "${MQTT_SERVER_CRT_B64:-}" ] || [ -z "${MQTT_SERVER_KEY_B64:-}" ];
then
  echo "ERROR: MQTT_SERVER_CRT_B64 y MQTT_SERVER_KEY_B64 son obligatorias."
  exit 1
fi

umask 077
mkdir -p /mosquitto/certs
printf '%s' "$MQTT_SERVER_CRT_B64" | base64 -d > /mosquitto/certs/server.crt
printf '%s' "$MQTT_SERVER_KEY_B64" | base64 -d > /mosquitto/certs/server.key

mosquitto_passwd -b -c /mosquitto/config/password_file "$MOSQUITTO_USERNAME"
"$MOSQUITTO_PASSWORD"

chown -R mosquitto:mosquitto /mosquitto/certs /mosquitto/config/password_file
/mosquitto/data

exec "$@"
