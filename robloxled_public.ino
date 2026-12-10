#include <ArduinoIoTCloud.h>
#include <Arduino_ConnectionHandler.h>

#define SECRET_SSID "supercoolwifi"
#define SECRET_OPTIONAL_PASS "wifi_password"

// Paste your Device ID and Secret Key here
#define SECRET_DEVICE_ID "<DEVICE ID>"
#define SECRET_DEVICE_KEY "<DEVICE KEY"

void onMyLedChange();
CloudSwitch myLed;

WiFiConnectionHandler ArduinoIoTPreferredConnection(SECRET_SSID, SECRET_OPTIONAL_PASS);

void initProperties() {
  // Both the ID and Secret Key are required here
  ArduinoCloud.setBoardId(SECRET_DEVICE_ID);
  ArduinoCloud.setSecretDeviceKey(SECRET_DEVICE_KEY);
  
  ArduinoCloud.addProperty(myLed, READWRITE, ON_CHANGE, onMyLedChange);
}

void setup() {
  Serial.begin(115200);
  delay(1500);

  initProperties();
  ArduinoCloud.begin(ArduinoIoTPreferredConnection);

  setDebugMessageLevel(2);
  ArduinoCloud.printDebugInfo();

  pinMode(13, OUTPUT);
}

void loop() {
  ArduinoCloud.update();
}

void onMyLedChange() {
  if (myLed) {
    digitalWrite(13, HIGH);
  } else {
    digitalWrite(13, LOW);
  }
}
