#include <ESPmDNS.h>
#include <WiFi.h>

#include "wifi_config.h"

const char *MDNS_HOST = "esp32";
const uint16_t TCP_PORT = 3333;

WiFiServer server(TCP_PORT);

void setup() {
  Serial.begin(115200);
  WiFi.mode(WIFI_STA);
  if (!connectToProvisionedWiFi()) {
    return;
  }

  if (MDNS.begin(MDNS_HOST)) {
    MDNS.addService("zeroone", "tcp", TCP_PORT);
  }
  server.begin();
  Serial.printf("TCP echo server at %s.local:%u\n", MDNS_HOST, TCP_PORT);
}

void loop() {
  WiFiClient client = server.available();
  if (!client) {
    delay(5);
    return;
  }

  client.setTimeout(2000);
  while (client.connected()) {
    if (client.available() == 0) {
      delay(2);
      continue;
    }

    String line = client.readStringUntil('\n');
    line.trim();
    client.print("TCP echo: ");
    client.println(line);
  }
  client.stop();
}
