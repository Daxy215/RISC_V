
#include <SoftwareSerial.h>

SoftwareSerial fpga(3, 2); // RX, TX

void setup() {
    Serial.begin(115200);
    fpga.begin(9600);

    Serial.println("FPGA UART Initialized.");
}

void loop() {
    while (fpga.available() > 0) {
        char receivedChar = fpga.read();

        Serial.write(receivedChar);
    }
}
