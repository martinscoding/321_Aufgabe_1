# Dokumentation - Containerisierte Smart-Home Umgebung

## 1. Kurzbeschreibung

Dieses Projekt demonstriert eine containerisierte Smart-Home-Umgebung mit mehreren Bash-basierten und mehreren Java-basierten Dummy-Sensoren. Die Sensoren senden fortlaufend Zufallswerte an einen MQTT-Broker. Grafana visualisiert die Live-Daten über eine selbst konfigurierte MQTT-Datenquelle.

## 2. Anforderungen aus der Aufgabenstellung

| Anforderung | Umsetzung |
|---|---|
| mehrere Bash-basierte Sensoren | Container `bash-r1`, `bash-r2`, `bash-r3` |
| mehrere Java-basierte Sensoren | Container `java-r1`, `java-r2`, `java-r3` |
| unterschiedliche MQTT Topics | `bash/r1`, `bash/r2`, `bash/r3`, `java/r1`, `java/r2`, `java/r3` |
| MQTT-Broker | Container `mqtt-broker` mit Eclipse Mosquitto |
| Grafana-Visualisierung | Container `grafana` mit MQTT-Datasource-Plugin |
| Bash-Daten in eigenem Panel | Dashboard Panel 1: Bash-Sensoren |
| Java-Daten in zweitem Panel | Dashboard Panel 2: Java-Sensoren |
| Testplan | `docs/TESTPLAN.md` |
| Testprotokoll | `docs/TESTPROTOKOLL.md` und optional `docs/test-results.md` |
| Reproduzierbarkeit | `docker-compose.yml`, Dockerfiles und Provisioning-Dateien im Repository |

## 3. Architektur

```text
Bash-Sensoren  ----\
                   > MQTT-Broker ----> Grafana MQTT Datasource ----> Dashboard Panel Bash
Java-Sensoren  ----/                                      \
                                                           ----> Dashboard Panel Java
```

Die Container kommunizieren im internen Docker-Netzwerk. Nur Grafana und der MQTT-Broker werden auf Host-Ports veröffentlicht.

## 4. Container und Aufgaben

| Container | Image / Build | Aufgabe |
|---|---|---|
| `mqtt-broker` | `eclipse-mosquitto:2` | MQTT-Broker, verteilt Nachrichten nach Pub/Sub-Prinzip |
| `grafana` | eigener Build aus `grafana/Dockerfile` | Grafana mit installiertem MQTT-Datasource-Plugin |
| `bash-r1` | eigener Build aus `bash-sensor/Dockerfile` | Bash-Sensor für `bash/r1` |
| `bash-r2` | eigener Build aus `bash-sensor/Dockerfile` | Bash-Sensor für `bash/r2` |
| `bash-r3` | eigener Build aus `bash-sensor/Dockerfile` | Bash-Sensor für `bash/r3` |
| `java-r1` | eigener Build aus `java-sensor/Dockerfile` | Java-Sensor für `java/r1` |
| `java-r2` | eigener Build aus `java-sensor/Dockerfile` | Java-Sensor für `java/r2` |
| `java-r3` | eigener Build aus `java-sensor/Dockerfile` | Java-Sensor für `java/r3` |

## 5. MQTT-Konzept

Die Sensoren publishen numerische Payloads. Das Topic beschreibt den Sensor und die Art der Quelle.

| Quelle | Topic | Payload |
|---|---|---|
| Bash Sensor 1 | `bash/r1` | Ganzzahl, z.B. `22` |
| Bash Sensor 2 | `bash/r2` | Ganzzahl, z.B. `61` |
| Bash Sensor 3 | `bash/r3` | Ganzzahl, z.B. `98` |
| Java Sensor 1 | `java/r1` | Dezimalzahl, z.B. `23.4` |
| Java Sensor 2 | `java/r2` | Dezimalzahl, z.B. `72.1` |
| Java Sensor 3 | `java/r3` | Dezimalzahl, z.B. `45.7` |

## 6. Grafana-Konfiguration

Grafana wird mit einem eigenen Dockerfile gebaut. Darin wird das MQTT-Datasource-Plugin installiert. Die Datenquelle wird automatisch über die Datei `grafana/provisioning/datasources/mqtt.yml` eingerichtet.

Wichtige Einstellung:

```yaml
jsonData:
  uri: tcp://mqtt-broker:1883
  clientID: grafana-smarthome
```

Das Dashboard wird über `grafana/provisioning/dashboards/dashboards.yml` und `grafana/dashboards/smarthome-mqtt.json` bereitgestellt.

## 7. Startanleitung

```bash
cp .env.example .env
docker compose up --build
```

Grafana ist danach erreichbar unter:

```text
http://localhost:3000
```

Login:

```text
admin / admin
```

## 8. Manuelle Prüfungen

Bash-Daten abonnieren:

```bash
docker compose exec mqtt-broker mosquitto_sub -t 'bash/#' -v
```

Java-Daten abonnieren:

```bash
docker compose exec mqtt-broker mosquitto_sub -t 'java/#' -v
```

Alle Container anzeigen:

```bash
docker compose ps
```

## 9. Testplanung und Protokollierung

Der Testplan befindet sich in `docs/TESTPLAN.md`. Ein Protokoll kann manuell in `docs/TESTPROTOKOLL.md` geführt oder automatisch mit folgendem Befehl erzeugt werden:

```bash
./scripts/test-stack.sh
```

Das Ergebnis wird in `docs/test-results.md` geschrieben.

## 10. Reproduzierbarkeit ab GitHub-Repo

Das Projekt enthält alle notwendigen Konfigurationsdateien:

- `docker-compose.yml`
- Dockerfile für Bash-Sensoren
- Dockerfile für Java-Sensoren
- Dockerfile für Grafana inklusive MQTT-Plugin
- Mosquitto-Konfiguration
- Grafana-Provisioning für Datenquelle und Dashboard
- Testplan und Dokumentation

Ein frischer Clone genügt:

```bash
git clone <repo-url>
cd <repo-name>
cp .env.example .env
docker compose up --build
```

## 11. Sicherheit und Grenzen der Demo

Diese Lösung ist für eine lokale Lern- und Demo-Umgebung gedacht. Der Mosquitto-Broker erlaubt anonyme Verbindungen. Für produktive Umgebungen müssten Benutzer, Passwörter, TLS und restriktivere Firewall-Regeln ergänzt werden.

Die Grafana-MQTT-Datenquelle visualisiert Live-Daten. Für langfristige Historie wäre zusätzlich eine Zeitreihendatenbank wie InfluxDB sinnvoll. Für die Aufgabenstellung ist jedoch die direkte MQTT-Visualisierung entscheidend.

## 12. Sparring-Partner

Sparring-Partner: ChatGPT als technischer Unterstützer. Falls die Abgabe im Zweierteam erfolgt, hier zusätzlich den Namen der zweiten Person eintragen.
