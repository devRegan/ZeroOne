#include <ESPmDNS.h>
#include <WiFi.h>
#include <WiFiUdp.h>

#include "wifi_config.h"

const char *MDNS_HOST = "esp32";
const uint16_t UDP_PORT = 3334;

WiFiUDP udp;
char packetBuffer[512];

void setup() {
  Serial.begin(115200);
  WiFi.mode(WIFI_STA);
  if (!connectToProvisionedWiFi()) {
    return;
  }

  if (MDNS.begin(MDNS_HOST)) {
    MDNS.addService("zeroone-udp", "udp", UDP_PORT);
  }
  udp.begin(UDP_PORT);
  Serial.printf("UDP echo server at %s.local:%u\n", MDNS_HOST, UDP_PORT);
}

void loop() {
  const int packetSize = udp.parsePacket();
  if (packetSize <= 0) {
    delay(5);
    return;
  }

  const int count = udp.read(packetBuffer, sizeof(packetBuffer) - 1);
  if (count < 0) {
    return;
  }
  packetBuffer[count] = '\0';
  const IPAddress sender = udp.remoteIP();
  const uint16_t senderPort = udp.remotePort();
  udp.beginPacket(sender, senderPort);
  udp.printf("UDP echo: %s", packetBuffer);
  udp.endPacket();
}
