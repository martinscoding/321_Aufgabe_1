FROM alpine:3.20
RUN apk add --no-cache bash mosquitto-clients
COPY sensor.sh /usr/local/bin/sensor.sh
RUN chmod +x /usr/local/bin/sensor.sh
ENTRYPOINT ["/usr/local/bin/sensor.sh"]
