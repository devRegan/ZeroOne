#include <WebServer.h>
#include <Preferences.h>
#include <WiFi.h>

const char *AP_SSID = "ZeroOne-Setup";
const char *AP_PASSWORD = "zeroone1234";

WebServer server(80);

void handleWifiProvisioning() {
  const String ssid = server.arg("ssid");
  const String password = server.arg("password");
  if (ssid.isEmpty()) {
    server.send(400, "text/plain", "Missing Wi-Fi name.");
    return;
  }

  Preferences preferences;
  preferences.begin("zeroone", false);
  preferences.putString("ssid", ssid);
  preferences.putString("password", password);
  preferences.end();

  server.send(202, "text/plain", "Credentials saved. Connecting to Wi-Fi.");
  WiFi.begin(ssid.c_str(), password.c_str());
  Serial.println("Saved Wi-Fi credentials and started connection.");
}

void setup() {
  Serial.begin(115200);
  WiFi.mode(WIFI_AP_STA);
  WiFi.softAPConfig(
      IPAddress(192, 168, 4, 1),
      IPAddress(192, 168, 4, 1),
      IPAddress(255, 255, 255, 0));
  WiFi.softAP(AP_SSID, AP_PASSWORD);

  server.on("/wifi", HTTP_POST, handleWifiProvisioning);
  server.begin();
  Serial.printf(
      "Join Wi-Fi AP %s (password: %s), then POST credentials to "
      "http://192.168.4.1/wifi\n",
      AP_SSID,
      AP_PASSWORD);
}

void loop() {
  server.handleClient();
  delay(2);
}
