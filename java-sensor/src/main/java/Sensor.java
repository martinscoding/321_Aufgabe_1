import org.eclipse.paho.client.mqttv3.IMqttDeliveryToken;
import org.eclipse.paho.client.mqttv3.MqttCallback;
import org.eclipse.paho.client.mqttv3.MqttClient;
import org.eclipse.paho.client.mqttv3.MqttConnectOptions;
import org.eclipse.paho.client.mqttv3.MqttMessage;

import java.nio.charset.StandardCharsets;
import java.util.Locale;
import java.util.Random;

public class Sensor {
    public static void main(String[] args) throws Exception {
        String broker = getValue(args, 0, "MQTT_BROKER", "tcp://localhost:1883");
        String pubTopic = getValue(args, 1, "PUB_TOPIC", "java/r1");
        String subTopic = getValue(args, 2, "SUB_TOPIC", "java/#");
        String sensorName = getValue(args, 3, "SENSOR_NAME", "java-r1");
        int intervalMs = getInt("INTERVAL_MS", 2000);
        double minValue = getDouble("MIN_VALUE", 18.0);
        double maxValue = getDouble("MAX_VALUE", 28.0);

        if (maxValue < minValue) {
            throw new IllegalArgumentException("MAX_VALUE muss groesser oder gleich MIN_VALUE sein.");
        }

        String clientId = sensorName + "-" + System.currentTimeMillis();
        MqttClient client = new MqttClient(broker, clientId);
        MqttConnectOptions options = new MqttConnectOptions();
        options.setCleanSession(true);
        options.setAutomaticReconnect(true);

        client.setCallback(new MqttCallback() {
            @Override
            public void connectionLost(Throwable cause) {
                System.out.println("Verbindung verloren: " + cause.getMessage());
            }

            @Override
            public void messageArrived(String topic, MqttMessage message) {
                System.out.println("Empfangen [" + topic + "]: " + new String(message.getPayload(), StandardCharsets.UTF_8));
            }

            @Override
            public void deliveryComplete(IMqttDeliveryToken token) {
                // keine Aktion erforderlich
            }
        });

        System.out.println("Starte Java-Sensor " + sensorName + " -> " + broker + " topic=" + pubTopic);
        client.connect(options);
        client.subscribe(subTopic);

        Random random = new Random();
        while (true) {
            double value = minValue + random.nextDouble() * (maxValue - minValue);
            String payload = String.format(Locale.US, "%.1f", value);

            MqttMessage message = new MqttMessage(payload.getBytes(StandardCharsets.UTF_8));
            message.setQos(0);
            client.publish(pubTopic, message);

            System.out.println(sensorName + " sendet an " + pubTopic + ": " + payload);
            Thread.sleep(intervalMs);
        }
    }

    private static String getValue(String[] args, int index, String envName, String defaultValue) {
        if (args.length > index) {
            return args[index];
        }
        String envValue = System.getenv(envName);
        return envValue != null && !envValue.isBlank() ? envValue : defaultValue;
    }

    private static int getInt(String envName, int defaultValue) {
        String envValue = System.getenv(envName);
        if (envValue == null || envValue.isBlank()) {
            return defaultValue;
        }
        return Integer.parseInt(envValue);
    }

    private static double getDouble(String envName, double defaultValue) {
        String envValue = System.getenv(envName);
        if (envValue == null || envValue.isBlank()) {
            return defaultValue;
        }
        return Double.parseDouble(envValue);
    }
}
