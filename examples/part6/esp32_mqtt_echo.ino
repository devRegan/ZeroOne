#include <PubSubClient.h>
#include <WiFi.h>

#include "wifi_config.h"

const uint16_t MQTT_PORT = 1883;
const char *COMMAND_TOPIC = "zeroone/command";
const char *RESPONSE_TOPIC = "zeroone/response";

WiFiClient wifiClient;
PubSubClient mqtt(wifiClient);

void handleMessage(char *topic, uint8_t *payload, unsigned int length) {
  if (strcmp(topic, COMMAND_TOPIC) != 0) {
    return;
  }
  String reply = "ESP32 echo: ";
  for (unsigned int index = 0; index < length; ++index) {
    reply += static_cast<char>(payload[index]);
  }
  mqtt.publish(RESPONSE_TOPIC, reply.c_str());
}

void connectMqtt() {
  while (!mqtt.connected()) {
    const String clientId =
        String("zeroone-esp32-") + String(static_cast<uint32_t>(ESP.getEfuseMac()), HEX);
    if (!mqtt.connect(clientId.c_str())) {
      delay(2000);
    }
  }
  mqtt.subscribe(COMMAND_TOPIC, 1);
}

void setup() {
  Serial.begin(115200);
  WiFi.mode(WIFI_STA);
  if (!connectToProvisionedWiFi()) {
    return;
  }

  mqtt.setServer(MQTT_BROKER_IP, MQTT_PORT);
  mqtt.setCallback(handleMessage);
  Serial.printf(
      "MQTT echo client connected to broker %s:%u\n",
      MQTT_BROKER_IP,
      MQTT_PORT);
}

void loop() {
  if (!mqtt.connected()) {
    connectMqtt();
  }
  mqtt.loop();
  delay(2);
}
