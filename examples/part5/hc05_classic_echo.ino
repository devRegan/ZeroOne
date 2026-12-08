#include <SoftwareSerial.h>

// Arduino Uno: HC-05 TX -> pin 10, HC-05 RX <- pin 11 through a level divider.
SoftwareSerial bluetooth(10, 11);

char lineBuffer[128];
size_t lineLength = 0;
bool droppingLine = false;

void setup() {
  Serial.begin(9600);
  bluetooth.begin(9600);
  Serial.println("HC-05 line echo ready");
}

void loop() {
  while (bluetooth.available() > 0) {
    const char value = static_cast<char>(bluetooth.read());
    if (value == '\r') {
      continue;
    }

    if (value == '\n') {
      if (!droppingLine) {
        lineBuffer[lineLength] = '\0';
        bluetooth.print("echo: ");
        bluetooth.println(lineBuffer);
        Serial.println(lineBuffer);
      } else {
        bluetooth.println("error: line too long");
      }
      lineLength = 0;
      droppingLine = false;
      continue;
    }

    if (lineLength < sizeof(lineBuffer) - 1) {
      lineBuffer[lineLength++] = value;
    } else {
      droppingLine = true;
    }
  }
}
