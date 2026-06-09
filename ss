#include <SPI.h>
#include <MFRC522.h>
#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <Servo.h>

#define SS_PIN 10
#define RST_PIN 9

MFRC522 rfid(SS_PIN, RST_PIN);
Servo gateServo;

LiquidCrystal_I2C lcd(0x27, 16, 2);

// الزوايا
const int CLOSED_ANGLE = 0;
const int OPEN_ANGLE = 90;

void setup() {
  Serial.begin(9600);

  SPI.begin();
  rfid.PCD_Init();

  gateServo.attach(6);
  gateServo.write(CLOSED_ANGLE);

  lcd.init();
  lcd.backlight();

  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("System Ready");

  Serial.println("Ready...");
}

void loop() {

  if (!rfid.PICC_IsNewCardPresent()) return;
  if (!rfid.PICC_ReadCardSerial()) return;

  String uid = "";

  for (byte i = 0; i < rfid.uid.size; i++) {
    uid += String(rfid.uid.uidByte[i], HEX);
    uid += " ";
  }

  uid.toLowerCase();

  Serial.print("UID: ");
  Serial.println(uid);

  // الكارت الأول
  if (uid.indexOf("8d e5 22 3") >= 0) {

    lcd.clear();
    lcd.setCursor(0, 0);
    lcd.print("Welcome Marco");

    gateServo.write(OPEN_ANGLE);
    delay(2000);

    gateServo.write(CLOSED_ANGLE);
  }

  // الكارت الثاني
  else if (uid.indexOf("b 8d 3c 3") >= 0) {

    lcd.clear();
    lcd.setCursor(0, 0);
    lcd.print("Welcome Gianni");

    gateServo.write(OPEN_ANGLE);
    delay(2000);

    gateServo.write(CLOSED_ANGLE);
  }

  else {

    lcd.clear();
    lcd.setCursor(0, 0);
    lcd.print("Access Denied");
  }

  rfid.PICC_HaltA();
  rfid.PCD_StopCrypto1();

  delay(2000);

  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("Scan Card");
}
