#pragma once

#include <Preferences.h>
#include <WiFi.h>

const char *const MQTT_BROKER_IP = "192.168.0.121";

inline bool connectToProvisionedWiFi() {
  Preferences preferences;
  preferences.begin("zeroone", true);
  const String ssid = preferences.getString("ssid");
  const String password = preferences.getString("password");
  preferences.end();

  if (ssid.isEmpty()) {
    Serial.println(
        "No provisioned Wi-Fi credentials. Upload the provisioning sketch first.");
    return false;
  }

  WiFi.begin(ssid.c_str(), password.c_str());
  const unsigned long startedAt = millis();
  while (WiFi.status() != WL_CONNECTED &&
         millis() - startedAt < 30000) {
    delay(250);
  }
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("Could not connect to the provisioned Wi-Fi network.");
    return false;
  }

  const String address = WiFi.localIP().toString();
  Serial.printf("Connected to Wi-Fi; IP: %s\n", address.c_str());
  return true;
}
