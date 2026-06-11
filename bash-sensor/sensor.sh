#!/usr/bin/env bash
set -euo pipefail

MQTT_HOST="${MQTT_HOST:-mqtt-broker}"
MQTT_PORT="${MQTT_PORT:-1883}"
TOPIC="${TOPIC:-bash/r1}"
SENSOR_NAME="${SENSOR_NAME:-bash-r1}"
INTERVAL_SECONDS="${INTERVAL_SECONDS:-1}"
MIN_VALUE="${MIN_VALUE:-0}"
MAX_VALUE="${MAX_VALUE:-100}"

if (( MAX_VALUE < MIN_VALUE )); then
  echo "Fehler: MAX_VALUE muss groesser oder gleich MIN_VALUE sein." >&2
  exit 1
fi

echo "Starte Bash-Sensor $SENSOR_NAME -> mqtt://$MQTT_HOST:$MQTT_PORT topic=$TOPIC"

while true; do
  RANGE=$((MAX_VALUE - MIN_VALUE + 1))
  VALUE=$((MIN_VALUE + RANDOM % RANGE))

  # Der Payload ist absichtlich rein numerisch, damit die Grafana-MQTT-Datenquelle
  # den Wert direkt als Zeitreihe interpretieren kann.
  mosquitto_pub -h "$MQTT_HOST" -p "$MQTT_PORT" -t "$TOPIC" -m "$VALUE"
  echo "$SENSOR_NAME sendet an $TOPIC: $VALUE"
  sleep "$INTERVAL_SECONDS"
done
