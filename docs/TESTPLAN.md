# Testplan - Container-Migration Smart-Home Projekt

## Ziel

Der Testplan überprüft, ob die containerisierte Smart-Home-Umgebung reproduzierbar startet und ob Bash-Sensoren, Java-Sensoren, MQTT-Broker und Grafana korrekt zusammenspielen.

## Testumgebung

| Punkt | Wert |
|---|---|
| Host | Linux VM, Docker Engine, Docker Compose Plugin |
| Startbefehl | `docker compose up --build` |
| Grafana | `http://localhost:3000` |
| MQTT Host-Port | `1884` |
| MQTT intern | `mqtt-broker:1883` |

## Testfälle

| ID | Komponente | Testschritt | Erwartetes Ergebnis |
|---|---|---|---|
| T01 | Build | `docker compose build` ausführen | Bash-, Java- und Grafana-Images werden ohne Fehler gebaut. |
| T02 | Start | `docker compose up` starten | Alle sieben Container laufen: MQTT, Grafana, 3 Bash-Sensoren, 3 Java-Sensoren. |
| T03 | MQTT Broker | `docker compose exec mqtt-broker mosquitto_pub -t test/manual -m 42` und parallel `mosquitto_sub` nutzen | Nachricht `test/manual 42` kommt an. |
| T04 | Bash-Sensoren | `docker compose exec mqtt-broker mosquitto_sub -t 'bash/#' -v` | Es erscheinen fortlaufend Werte für `bash/r1`, `bash/r2`, `bash/r3`. |
| T05 | Java-Sensoren | `docker compose exec mqtt-broker mosquitto_sub -t 'java/#' -v` | Es erscheinen fortlaufend Werte für `java/r1`, `java/r2`, `java/r3`. |
| T06 | Grafana Login | `http://localhost:3000` öffnen | Login mit `admin/admin` möglich. |
| T07 | MQTT-Datenquelle | Grafana > Connections > Data sources > `MQTT Broker` prüfen | Datenquelle ist provisioniert und zeigt auf `tcp://mqtt-broker:1883`. |
| T08 | Dashboard | Dashboard `Smart Home MQTT Live Dashboard` öffnen | Zwei Panels sind sichtbar: Bash-Sensoren und Java-Sensoren. |
| T09 | Bash-Panel | Bash-Panel 30 Sekunden beobachten | Linien bzw. Werte für `bash/r1`, `bash/r2`, `bash/r3` aktualisieren sich live. |
| T10 | Java-Panel | Java-Panel 30 Sekunden beobachten | Linien bzw. Werte für `java/r1`, `java/r2`, `java/r3` aktualisieren sich live. |
| T11 | Neustart | `docker compose restart mqtt-broker` ausführen | Sensoren verbinden sich erneut bzw. senden nach kurzer Zeit weiter. |
| T12 | Reproduzierbarkeit | `docker compose down -v`, danach `docker compose up --build` | Stack startet auf leerem System erneut reproduzierbar. |

## Akzeptanzkriterien

Die Lösung gilt als erfolgreich, wenn:

1. alle Container ohne manuelle Nacharbeit starten,
2. Bash- und Java-Sensoren auf unterschiedlichen Topics senden,
3. der MQTT-Broker Nachrichten für `bash/#` und `java/#` annimmt und verteilt,
4. Grafana eine selbst konfigurierte MQTT-Datenquelle besitzt,
5. das Dashboard Bash- und Java-Daten in getrennten Panels visualisiert,
6. das Projekt durch die Dateien im Repository reproduzierbar ist.
