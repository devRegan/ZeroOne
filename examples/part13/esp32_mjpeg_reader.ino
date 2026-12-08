#include <WiFi.h>

const char *wifiSsid = "YOUR_WIFI_SSID";
const char *wifiPassword = "YOUR_WIFI_PASSWORD";
const char *phoneIp = "192.168.1.20";
const uint16_t phonePort = 8080;

WiFiClient streamClient;

String readRawLine() {
  String line;
  while (streamClient.connected()) {
    const int value = streamClient.read();
    if (value < 0) {
      delay(1);
      continue;
    }
    if (value == '\n') {
      if (line.endsWith("\r")) line.remove(line.length() - 1);
      return line;
    }
    line += static_cast<char>(value);
  }
  return line;
}

class HttpBodyReader {
 public:
  HttpBodyReader(WiFiClient &client, bool chunked)
      : client_(client), chunked_(chunked) {}

  bool readLine(String &line) {
    line = "";
    while (true) {
      const int value = readByte();
      if (value < 0) return false;
      if (value == '\n') {
        if (line.endsWith("\r")) line.remove(line.length() - 1);
        return true;
      }
      line += static_cast<char>(value);
    }
  }

  bool readExactly(uint8_t *buffer, size_t length) {
    size_t offset = 0;
    while (offset < length) {
      if (!ensureChunk()) return false;
      const size_t count = chunked_
                               ? min(length - offset, chunkRemaining_)
                               : length - offset;
      const size_t received = client_.readBytes(buffer + offset, count);
      if (received == 0) return false;
      offset += received;
      if (chunked_) chunkRemaining_ -= received;
    }
    return true;
  }

 private:
  WiFiClient &client_;
  bool chunked_;
  size_t chunkRemaining_ = 0;
  bool consumeChunkEnding_ = false;
  bool finished_ = false;

  bool ensureChunk() {
    if (!chunked_ || chunkRemaining_ > 0) return !finished_;
    if (consumeChunkEnding_) {
      if (client_.read() != '\r' || client_.read() != '\n') return false;
      consumeChunkEnding_ = false;
    }
    String sizeLine = readRawLine();
    const int extension = sizeLine.indexOf(';');
    if (extension >= 0) sizeLine.remove(extension);
    chunkRemaining_ = strtoul(sizeLine.c_str(), nullptr, 16);
    if (chunkRemaining_ == 0) {
      while (readRawLine().length() > 0) {}
      finished_ = true;
      return false;
    }
    consumeChunkEnding_ = true;
    return true;
  }

  int readByte() {
    if (!ensureChunk()) return -1;
    const int value = client_.read();
    if (value >= 0 && chunked_) {
      chunkRemaining_--;
      if (chunkRemaining_ == 0) consumeChunkEnding_ = true;
    }
    return value;
  }

  String readRawLine() {
    String line;
    while (client_.connected()) {
      const int value = client_.read();
      if (value < 0) {
        delay(1);
        continue;
      }
      if (value == '\n') {
        if (line.endsWith("\r")) line.remove(line.length() - 1);
        return line;
      }
      line += static_cast<char>(value);
    }
    return line;
  }
};

bool readOneFrame(HttpBodyReader &body) {
  String line;
  int contentLength = -1;
  while (body.readLine(line) && line.length() > 0) {
    if (line.startsWith("Content-Length:")) {
      contentLength = line.substring(strlen("Content-Length:")).toInt();
    }
  }
  if (contentLength < 0) return false;

  uint8_t buffer[256];
  uint32_t checksum = 0;
  int remaining = contentLength;
  while (remaining > 0) {
    const size_t count = min(static_cast<int>(sizeof(buffer)), remaining);
    if (!body.readExactly(buffer, count)) return false;
    for (size_t index = 0; index < count; index++) checksum += buffer[index];
    remaining -= count;
  }
  body.readLine(line);
  Serial.printf("Received JPEG: %d bytes, checksum %lu\n",
                contentLength, static_cast<unsigned long>(checksum));
  return true;
}

void connectToPhoneStream() {
  Serial.printf("Connecting to http://%s:%u/stream\n", phoneIp, phonePort);
  if (!streamClient.connect(phoneIp, phonePort)) {
    Serial.println("Could not connect. Check the phone IP and Wi-Fi network.");
    delay(2000);
    return;
  }
  streamClient.print("GET /stream HTTP/1.1\r\n");
  streamClient.printf("Host: %s:%u\r\n", phoneIp, phonePort);
  streamClient.print("Accept: multipart/x-mixed-replace\r\n");
  streamClient.print("Connection: keep-alive\r\n\r\n");

  const String status = readRawLine();
  if (!status.startsWith("HTTP/1.1 200")) {
    Serial.printf("Unexpected HTTP response: %s\n", status.c_str());
    streamClient.stop();
    return;
  }
  bool chunked = false;
  String line;
  while (true) {
    line = readRawLine();
    if (line.length() == 0) break;
    line.toLowerCase();
    if (line.indexOf("transfer-encoding:") == 0 &&
        line.indexOf("chunked") >= 0) {
      chunked = true;
    }
  }

  HttpBodyReader body(streamClient, chunked);
  while (streamClient.connected() && readOneFrame(body)) {
    delay(1);
  }
  streamClient.stop();
}

void setup() {
  Serial.begin(115200);
  WiFi.mode(WIFI_STA);
  WiFi.begin(wifiSsid, wifiPassword);
  Serial.print("Connecting to Wi-Fi");
  while (WiFi.status() != WL_CONNECTED) {
    delay(300);
    Serial.print(".");
  }
  Serial.printf("\nESP32 IP: %s\n", WiFi.localIP().toString().c_str());
}

void loop() {
  connectToPhoneStream();
  delay(1000);
}
