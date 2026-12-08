#include <ESPmDNS.h>
#include <WebServer.h>
#include <WiFi.h>

#include "wifi_config.h"

const char *MDNS_HOST = "esp32";

WebServer server(80);

void handleRootGet() {
  const String message = server.arg("message");
  server.send(
      200,
      "text/plain",
      message.isEmpty() ? "HTTP ready" : String("HTTP echo: ") + message);
}

void handleRootPost() {
  server.send(200, "text/plain", String("HTTP echo: ") + server.arg("plain"));
}

void handleState() {
  server.send(200, "text/plain", "ESP32 online");
}

void setup() {
  Serial.begin(115200);
  WiFi.mode(WIFI_STA);
  if (!connectToProvisionedWiFi()) {
    return;
  }

  if (MDNS.begin(MDNS_HOST)) {
    MDNS.addService("http", "tcp", 80);
  }
  server.on("/", HTTP_GET, handleRootGet);
  server.on("/", HTTP_POST, handleRootPost);
  server.on("/state", HTTP_GET, handleState);
  server.begin();
  Serial.printf("HTTP server at http://%s.local/\n", MDNS_HOST);
}

void loop() {
  server.handleClient();
  delay(2);
}
