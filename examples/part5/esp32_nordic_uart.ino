#include <BLE2902.h>
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>

static const char *DEVICE_NAME = "ZeroOne ESP32 UART";
static const char *SERVICE_UUID = "6E400001-B5A3-F393-E0A9-E50E24DCCA9E";
static const char *WRITE_UUID = "6E400002-B5A3-F393-E0A9-E50E24DCCA9E";
static const char *NOTIFY_UUID = "6E400003-B5A3-F393-E0A9-E50E24DCCA9E";

BLECharacteristic *notifyCharacteristic;
std::string pendingLine;
bool deviceConnected = false;

class ServerCallbacks : public BLEServerCallbacks {
  void onConnect(BLEServer *) override {
    deviceConnected = true;
  }

  void onDisconnect(BLEServer *server) override {
    deviceConnected = false;
    server->startAdvertising();
  }
};

class WriteCallbacks : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic *characteristic) override {
    const std::string incoming = characteristic->getValue();
    for (const char value : incoming) {
      if (value == '\r') {
        continue;
      }
      if (value == '\n') {
        pendingLine.insert(0, "echo: ");
        pendingLine.push_back('\n');
        notifyCharacteristic->setValue(pendingLine);
        if (deviceConnected) {
          notifyCharacteristic->notify();
        }
        pendingLine.clear();
      } else if (pendingLine.size() < 512) {
        pendingLine.push_back(value);
      } else {
        pendingLine.clear();
      }
    }
  }
};

void setup() {
  BLEDevice::init(DEVICE_NAME);
  BLEServer *server = BLEDevice::createServer();
  server->setCallbacks(new ServerCallbacks());

  BLEService *service = server->createService(SERVICE_UUID);
  notifyCharacteristic = service->createCharacteristic(
      NOTIFY_UUID,
      BLECharacteristic::PROPERTY_NOTIFY);
  notifyCharacteristic->addDescriptor(new BLE2902());

  BLECharacteristic *writeCharacteristic = service->createCharacteristic(
      WRITE_UUID,
      BLECharacteristic::PROPERTY_WRITE |
          BLECharacteristic::PROPERTY_WRITE_NR);
  writeCharacteristic->setCallbacks(new WriteCallbacks());

  service->start();
  BLEAdvertising *advertising = BLEDevice::getAdvertising();
  advertising->addServiceUUID(SERVICE_UUID);
  advertising->start();
}

void loop() {
  delay(20);
}
