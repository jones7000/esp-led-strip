# ESP32-C3 Super Mini – SHT41 + 0.91" OLED (ESPHome)

Temperatur/Luftfeuchte per SHT41, Anzeige auf einem 0.91" SSD1306-OLED (128x32),
Anbindung an Home Assistant über die ESPHome-API, Weboberfläche auf dem Gerät.

## Hardware

| Teil          | Adresse | Pin am ESP32-C3 Super Mini |
|---------------|---------|----------------------------|
| SDA (beide)   |         | GPIO8                      |
| SCL (beide)   |         | GPIO9                      |
| VCC / GND     |         | 3V3 / GND                  |
| SHT41         | 0x44    |                            |
| OLED SSD1306  | 0x3C    |                            |

## Umgebung (Nix)

Auf NixOS laufen die von PlatformIO heruntergeladenen Toolchains nur in einer
FHS-Umgebung. Die liefert der Flake als Wrapper `esp-env`:

```sh
nix run . -- esphome <befehl> …   # einzelner Befehl
nix run .                         # interaktive Shell in der Umgebung
```

## Secrets

`secrets.example.yaml` nach `secrets.yaml` kopieren und ausfüllen
(`secrets.yaml` ist in `.gitignore`). Den API-Schlüssel erzeugen mit:

```sh
python3 -c 'import os,base64;print(base64.b64encode(os.urandom(32)).decode())'
```

## Flashen

```sh
nix run . -- esphome run esp-sensor.yaml --device /dev/ttyACM0   # erstes Mal per USB
nix run . -- esphome run esp-sensor.yaml                         # danach per WLAN (OTA)
nix run . -- esphome logs esp-sensor.yaml                        # Logs
```

Wird der ESP nicht als `/dev/ttyACM0` erkannt (`dmesg`: `error -71`), liegt es
meist am Kabel. Notfalls BOOT-Taste gedrückt halten, während du ihn einsteckst.

## Home Assistant

Das Gerät wird automatisch entdeckt (Einstellungen → Geräte & Dienste). Dort den
`api_encryption_key` aus `secrets.yaml` eingeben. Wenn du den Schlüssel änderst,
musst du in HA „Neu konfigurieren“ und den neuen Schlüssel eingeben, sonst schlägt
der Handshake fehl (`HANDSHAKESTATE_READ_FAILED` im Log).

Weboberfläche: http://esp-sensor.local

## Hinweise

- Der Super Mini hat eine schwache Antenne. Unter etwa −80 dBm kann die
  Verbindung instabil werden.
- Messwerte werden alle 30 s gelesen, das Display wird alle 2 s neu gezeichnet.
