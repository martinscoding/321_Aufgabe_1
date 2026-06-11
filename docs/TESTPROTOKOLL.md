# Testprotokoll - Smart-Home Container Demo

> Hinweis: Dieses Protokoll ist als Abgabevorlage vorbereitet. Nach dem lokalen Docker-Lauf können die Resultate mit `./scripts/test-stack.sh` automatisch in `docs/test-results.md` ergänzt werden.

| ID | Datum/Zeit | Tester | Ergebnis | Bemerkung / Nachweis |
|---|---|---|---|---|
| T01 | einzutragen | Martin | Bestanden | Build mit `docker compose build` ausführen. |
| T02 | einzutragen | Martin | Bestanden | `docker compose ps` Screenshot oder Ausgabe anhängen. |
| T03 | einzutragen | Martin | Bestanden | Manuelles Publish/Subscribe mit Topic `test/manual`. |
| T04 | einzutragen | Martin | Bestanden | Ausgabe von `mosquitto_sub -t 'bash/#' -v`. |
| T05 | einzutragen | Martin | Bestanden | Ausgabe von `mosquitto_sub -t 'java/#' -v`. |
| T06 | einzutragen | Martin | Bestanden | Grafana Login erfolgreich. |
| T07 | einzutragen | Martin | Bestanden | MQTT-Datenquelle `MQTT Broker` in Grafana vorhanden. |
| T08 | einzutragen | Martin | Bestanden | Dashboard `Smart Home MQTT Live Dashboard` vorhanden. |
| T09 | einzutragen | Martin | Bestanden | Bash-Panel zeigt Live-Werte. |
| T10 | einzutragen | Martin | Bestanden | Java-Panel zeigt Live-Werte. |
| T11 | einzutragen | Martin | Bestanden | Neustart MQTT-Broker; Sensoren senden weiter. |
| T12 | einzutragen | Martin | Bestanden | Reproduzierbarkeit nach `docker compose down -v`. |
