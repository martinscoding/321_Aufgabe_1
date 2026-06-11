# Smart-Home Container Demo: Bash-Sensoren, Java-Sensoren, MQTT und Grafana

Dieses Repository ist eine lauffähige Demonstration einer containerisierten Smart-Home-Umgebung.

## Ziel der Lösung

- mehrere Bash-basierte Dummy-Sensoren aus SQ2x
- mehrere Java-basierte Dummy-Sensoren aus SQ3B
- ein zentraler MQTT-Broker mit Eclipse Mosquitto
- Grafana mit selbst provisionierter MQTT-Datenquelle
- ein Dashboard mit zwei Panels:
  - Bash-Daten: Topics `bash/r1`, `bash/r2`, `bash/r3`
  - Java-Daten: Topics `java/r1`, `java/r2`, `java/r3`

## Architektur

```text
bash-r1  ─┐
bash-r2  ─┼──> mqtt-broker ──> Grafana MQTT Datasource ──> Panel 1: Bash-Sensoren
bash-r3  ─┘

java-r1  ─┐
java-r2  ─┼──> mqtt-broker ──> Grafana MQTT Datasource ──> Panel 2: Java-Sensoren
java-r3  ─┘
```

## Voraussetzungen

- Docker Engine
- Docker Compose Plugin, also der Befehl `docker compose`
- Internet beim ersten Build, damit Docker Images und das Grafana-MQTT-Plugin geladen werden können

## Start

```bash
cp .env.example .env
docker compose up --build
```

Grafana öffnen:

```text
http://localhost:3000
```

Login aus `.env.example`:

```text
Benutzer: admin
Passwort: admin
```

Der MQTT-Broker ist vom Host standardmässig unter Port `1884` erreichbar, weil `1883` häufig bereits lokal belegt ist:

```text
localhost:1884
```

Innerhalb des Docker-Netzwerks verwenden alle Container:

```text
mqtt-broker:1883
```

## Wichtige Container

| Service | Funktion |
|---|---|
| `mqtt-broker` | Eclipse Mosquitto MQTT-Broker |
| `grafana` | Grafana mit installiertem MQTT-Datasource-Plugin |
| `bash-r1`, `bash-r2`, `bash-r3` | Bash-Sensoren, senden Zufallswerte |
| `java-r1`, `java-r2`, `java-r3` | Java-Sensoren, senden Zufallswerte per Eclipse Paho MQTT Client |

## MQTT Topics

| Sensortyp | Container | Topic | Beispielwert |
|---|---|---|---|
| Bash | `bash-r1` | `bash/r1` | `22` |
| Bash | `bash-r2` | `bash/r2` | `61` |
| Bash | `bash-r3` | `bash/r3` | `98` |
| Java | `java-r1` | `java/r1` | `23.4` |
| Java | `java-r2` | `java/r2` | `72.1` |
| Java | `java-r3` | `java/r3` | `45.7` |

## Manuelle MQTT-Prüfung

Alle Bash-Sensorwerte anzeigen:

```bash
docker compose exec mqtt-broker mosquitto_sub -t 'bash/#' -v
```

Alle Java-Sensorwerte anzeigen:

```bash
docker compose exec mqtt-broker mosquitto_sub -t 'java/#' -v
```

Einzelwert manuell publizieren:

```bash
docker compose exec mqtt-broker mosquitto_pub -t test/manual -m 42
```

## Automatisiertes Testprotokoll erzeugen

Wenn der Stack läuft, kann ein Testprotokoll erzeugt werden:

```bash
./scripts/test-stack.sh
```

Das Protokoll wird hier geschrieben:

```text
docs/test-results.md
```

## Stoppen und Aufräumen

```bash
docker compose down
```

Auch Volumes löschen:

```bash
docker compose down -v
```

## Abgabe

Die Dokumentation liegt unter:

```text
docs/DOKUMENTATION.md
docs/TESTPLAN.md
docs/TESTPROTOKOLL.md
docs/DOKUMENTATION.pdf
```

Für eine GitHub-Abgabe dieses Verzeichnis als Repository initialisieren:

```bash
git init
git add .
git commit -m "Containerisierte Smart-Home Demo"
```
