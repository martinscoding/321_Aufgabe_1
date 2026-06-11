FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -q -DskipTests dependency:go-offline
COPY src ./src
RUN mvn -q -DskipTests package

FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /app/target/mqtt-sensor.jar /app/mqtt-sensor.jar
ENV MQTT_BROKER=tcp://mqtt-broker:1883 \
    PUB_TOPIC=java/r1 \
    SUB_TOPIC=java/# \
    SENSOR_NAME=java-r1 \
    INTERVAL_MS=2000 \
    MIN_VALUE=18 \
    MAX_VALUE=28
ENTRYPOINT ["java", "-jar", "/app/mqtt-sensor.jar"]
