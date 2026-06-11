#!/usr/bin/env bash
set -euo pipefail

RESULT_FILE="docs/test-results.md"
GRAFANA_PORT="${GRAFANA_HOST_PORT:-3000}"
GRAFANA_USER="${GRAFANA_ADMIN_USER:-admin}"
GRAFANA_PASS="${GRAFANA_ADMIN_PASSWORD:-admin}"

mkdir -p docs
{
  echo "# Testprotokoll - Smart-Home Container Demo"
  echo
  echo "Datum: $(date -Iseconds)"
  echo "Host: $(hostname)"
  echo
  echo "## 1. Docker Compose Status"
  echo '```text'
  docker compose ps || true
  echo '```'
  echo
  echo "## 2. Logs der Sensoren, letzter Ausschnitt"
  for service in bash-r1 bash-r2 bash-r3 java-r1 java-r2 java-r3; do
    echo
    echo "### $service"
    echo '```text'
    docker compose logs --tail=8 "$service" || true
    echo '```'
  done
  echo
  echo "## 3. MQTT Live-Messages bash/#, 6 Sekunden"
  echo '```text'
  docker compose exec -T mqtt-broker sh -c "timeout 8 mosquitto_sub -h localhost -t 'bash/#' -C 5 -v" || true
  echo '```'
  echo
  echo "## 4. MQTT Live-Messages java/#, 6 Sekunden"
  echo '```text'
  docker compose exec -T mqtt-broker sh -c "timeout 8 mosquitto_sub -h localhost -t 'java/#' -C 5 -v" || true
  echo '```'
  echo
  echo "## 5. MQTT Publish/Subscribe Funktionstest"
  echo '```text'
  docker compose exec -T mqtt-broker sh -c "mosquitto_sub -h localhost -t test/manual -C 1 -v & subpid=\$!; sleep 1; mosquitto_pub -h localhost -t test/manual -m 42; wait \$subpid" || true
  echo '```'
  echo
  echo "## 6. Grafana Health API"
  echo '```text'
  curl -s "http://localhost:${GRAFANA_PORT}/api/health" || true
  echo
  echo '```'
  echo
  echo "## 7. Grafana Dashboard vorhanden"
  echo '```text'
  curl -s -u "${GRAFANA_USER}:${GRAFANA_PASS}" "http://localhost:${GRAFANA_PORT}/api/search?query=Smart%20Home" || true
  echo
  echo '```'
  echo
  echo "## Bewertung"
  echo "- PASS, wenn alle Container laufen, MQTT unter bash/# und java/# Werte liefert, Grafana erreichbar ist und das Dashboard gelistet wird."
} > "$RESULT_FILE"

echo "Testprotokoll geschrieben: $RESULT_FILE"
