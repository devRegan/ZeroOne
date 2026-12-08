// HC-SR04 distance stream for ZeroOne's Sensor Monitor.
// Connect TRIG to pin 5 and ECHO to pin 18 (ESP32) or pin 6 (Uno).
// On ESP32, use a voltage divider so the 5 V ECHO signal is reduced to 3.3 V.

#if defined(ARDUINO_ARCH_ESP32)
const uint8_t TRIG_PIN = 5;
const uint8_t ECHO_PIN = 18;
#else
const uint8_t TRIG_PIN = 5;
const uint8_t ECHO_PIN = 6;
#endif

void setup() {
  pinMode(TRIG_PIN, OUTPUT);
  pinMode(ECHO_PIN, INPUT);
  digitalWrite(TRIG_PIN, LOW);
  Serial.begin(115200);
}

void loop() {
  digitalWrite(TRIG_PIN, LOW);
  delayMicroseconds(2);
  digitalWrite(TRIG_PIN, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG_PIN, LOW);

  const unsigned long duration = pulseIn(ECHO_PIN, HIGH, 30000UL);
  const float distanceCm = duration == 0 ? -1.0f : duration * 0.0343f / 2.0f;

  // The app's line parser reads one numeric value from each newline.
  Serial.println(distanceCm, 1);
  delay(100);
}
