# esp-led-strip

ESPHome firmware for an **ESP32-C3 Super Mini** with an SHT41 temperature/humidity sensor
and a dimmable single-color LED strip. Integrates with Home Assistant via the ESPHome API
and ships a small web UI on the device.

## Features

- 🌡️ Temperature & humidity (SHT41, every 30 s)
- 💡 Dimmable LED strip via PWM (HW-532 / D4184 MOSFET module)
- ✨ Effects: blink, fast blink, pulse (adjustable cycle duration)
- 🌅 Fade-in / fade-out buttons with adjustable duration
- 🏠 Home Assistant auto-discovery, encrypted API, OTA updates
- 🌐 Password-protected web UI
- ❄️ Nix flake with an FHS environment for ESPHome/PlatformIO on NixOS

## Hardware

| Part            | ESP32-C3 pin         |
|-----------------|----------------------|
| SHT41 SDA / SCL | GPIO8 / GPIO9 (0x44) |
| SHT41 VCC / GND | 3V3 / GND            |
| HW-532 PWM      | GPIO4                |
| HW-532 GND      | GND                  |
| MP1584 OUT+ / − | 5V / GND             |

Power supply → MP1584 buck converter → ESP (5V pin) and strip+.
Strip− goes to **LOAD−** of the HW-532 (the D4184 switches ground, not plus).

## Getting started

```sh
cp secrets.example.yaml secrets.yaml   # fill in Wi-Fi, OTA, API key, web login
openssl rand -base64 32                # generate api_encryption_key
```

Flash (via the Nix flake, which provides the `esp-env` FHS wrapper):

```sh
nix run . -- esphome run esp-sensor.yaml --device /dev/ttyACM0   # first time via USB
nix run . -- esphome run esp-sensor.yaml --device <device-ip>    # afterwards via OTA
nix run . -- esphome logs esp-sensor.yaml
```

Not on NixOS? Plain `esphome run esp-sensor.yaml` works as well.

## Devices

Shared config lives in `common.yaml`; each device file only sets its name:

| File                | Hostname             |
|---------------------|----------------------|
| `esp-sensor.yaml`   | `esp-sensor.local`   |
| `esp-sensor-2.yaml` | `esp-sensor-2.local` |

To add a device, copy a device file and change `name` / `friendly_name` (must be unique).

## Troubleshooting

- **Not detected as `/dev/ttyACM0`** (`dmesg`: `error -71`): usually the cable. Hold BOOT while plugging in.
- **`HANDSHAKESTATE_READ_FAILED`** in the log: the API key changed – reconfigure the device in Home Assistant.
- **Unstable Wi-Fi**: the Super Mini antenna is weak; below ~−80 dBm connections get flaky.
