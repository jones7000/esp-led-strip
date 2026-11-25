{
  description = "ESP32-C3 Super Mini – ESPHome (SHT41 + SSD1306 0.91\" OLED)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };

      # PlatformIO lädt vorgebaute Toolchains (riscv32-esp-elf-gcc, esptool …),
      # die auf NixOS nur in einer FHS-Umgebung laufen.
      fhs = pkgs.buildFHSEnv {
        name = "esp-env";
        targetPkgs = p: with p; [
          esphome
          platformio-core
          python3
          git
          zlib
          libusb1
          udev
          ncurses
          stdenv.cc.cc.lib
        ];
        profile = ''
          export PLATFORMIO_CORE_DIR="$PWD/.platformio"
          export ESPHOME_IS_HA_ADDON=""
        '';
        # `esp-env`            -> interaktive Shell
        # `esp-env esphome …`  -> Befehl direkt in der FHS-Umgebung ausführen
        runScript = pkgs.writeShellScript "esp-env-run" ''
          if [ $# -gt 0 ]; then exec "$@"; else exec "''${SHELL:-bash}"; fi
        '';
      };
    in {
      devShells.${system}.default = pkgs.mkShell { packages = [ fhs ]; };
      packages.${system}.default = fhs;
    };
}
