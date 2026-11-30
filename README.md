# ESP32-C3 Super Mini – SHT41 + LED-Strip (ESPHome)

Temperatur/Luftfeuchte per SHT41 und ein einfarbiger LED-Strip (3× AA, ~4,5 V),
gedimmt über ein HW-532-Modul (PC817 + D4184). Anbindung an Home Assistant über die ESPHome-API,
Weboberfläche auf dem Gerät.

## Hardware

| Teil              | Pin am ESP32-C3 Super Mini |
|-------------------|----------------------------|
| SHT41 SDA         | GPIO8 (I²C-Adresse 0x44)   |
| SHT41 SCL         | GPIO9                      |
| SHT41 VCC / GND   | 3V3 / GND                  |
| HW-532 PWM        | GPIO4                      |
| HW-532 GND        | GND                        |
| MP1584 OUT+ / −   | 5V / GND                   |

Netzteil → MP1584 → ESP (5V-Pin) und Strip+. Strip− an LOAD− des HW-532
(der D4184 schaltet die Masse, nicht das Plus).

## LED-Steuerung

- **LED Strip** (Licht): an/aus und Helligkeit, Übergang standardmäßig 1 s.
- **Effekte** (Dropdown am Licht): *Blinken* (0,5 s), *Blinken schnell*
  (0,15 s), *Pulsieren* (weiches Auf- und Abblenden in Schleife, Dauer
  eines Zyklus über **Puls-Dauer** einstellbar, 0,5–20 s, Standard 4 s).
- **Einblenden** / **Ausblenden** (Buttons): langsam von 1 % auf 100 % bzw.
  bis aus. Die Dauer stellt **Fade-Dauer** ein (1–60 s, Standard 5 s).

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

## Geräte

Die Konfiguration steckt in `common.yaml`. Jedes Gerät hat eine eigene kleine
Datei, die nur Name und Anzeigenamen setzt:

| Datei               | Hostname             |
|---------------------|----------------------|
| `esp-sensor.yaml`   | `esp-sensor.local`   |
| `esp-sensor-2.yaml` | `esp-sensor-2.local` |

Für ein weiteres Gerät `esp-sensor-2.yaml` kopieren und `name` und
`friendly_name` ändern. Der Name muss eindeutig sein, sonst stören sich die
Geräte gegenseitig (mDNS, Home Assistant).

## Flashen

```sh
nix run . -- esphome run esp-sensor.yaml --device /dev/ttyACM0   # erstes Mal per USB
nix run . -- esphome run esp-sensor.yaml                         # danach per WLAN (OTA)
nix run . -- esphome logs esp-sensor.yaml                        # Logs
```

Für Gerät 2 dasselbe mit `esp-sensor-2.yaml`. Nach einer Änderung an
`common.yaml` jedes Gerät einzeln per OTA flashen.

Wird der ESP nicht als `/dev/ttyACM0` erkannt (`dmesg`: `error -71`), liegt es
meist am Kabel. Notfalls BOOT-Taste gedrückt halten, während du ihn einsteckst.

## Home Assistant

Das Gerät wird automatisch entdeckt (Einstellungen → Geräte & Dienste). Dort den
`api_encryption_key` aus `secrets.yaml` eingeben. Wenn du den Schlüssel änderst,
musst du in HA „Neu konfigurieren“ und den neuen Schlüssel eingeben, sonst schlägt
der Handshake fehl (`HANDSHAKESTATE_READ_FAILED` im Log).

Weboberfläche: http://esp-sensor.local bzw. http://esp-sensor-2.local

## Hinweise

- Der Super Mini hat eine schwache Antenne. Unter etwa −80 dBm kann die
  Verbindung instabil werden.
- Messwerte werden alle 30 s gelesen.
