#include <ESPmDNS.h>
#include <WiFi.h>
#include <WebSocketsServer.h>

#include "wifi_config.h"

const char *MDNS_HOST = "esp32";
const uint16_t WEBSOCKET_PORT = 81;

WebSocketsServer webSocket(WEBSOCKET_PORT);

void handleWebSocket(
    uint8_t client,
    WStype_t type,
    uint8_t *payload,
    size_t length) {
  if (type == WStype_BIN) {
    webSocket.sendBIN(client, payload, length);
  } else if (type == WStype_TEXT) {
    String message;
    message.reserve(length);
    for (size_t index = 0; index < length; ++index) {
      message += static_cast<char>(payload[index]);
    }
    webSocket.sendTXT(client, String("WebSocket echo: ") + message);
  }
}

void setup() {
  Serial.begin(115200);
  WiFi.mode(WIFI_STA);
  if (!connectToProvisionedWiFi()) {
    return;
  }

  if (MDNS.begin(MDNS_HOST)) {
    MDNS.addService("zeroone-ws", "tcp", WEBSOCKET_PORT);
  }
  webSocket.begin();
  webSocket.onEvent(handleWebSocket);
  Serial.printf(
      "WebSocket echo server at ws://%s.local:%u/\n",
      MDNS_HOST,
      WEBSOCKET_PORT);
}

void loop() {
  webSocket.loop();
  delay(2);
}
