{
  description = "A minimal flake template that you can adapt to your own project";

  inputs.nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0";

  inputs.flake-utils.url = "github:numtide/flake-utils";

  outputs =
    { self, nixpkgs, flake-utils, ... }@inputs:
    flake-utils.lib.eachDefaultSystem (system:
      let

        overlay = final: prev:{
          zephyr-sdk = final.callPackage ./zephyr-sdk {
            gnuToolchains = [ "arm-zephyr-eabi" "xtensa-espressif_esp32s3_zephyr-elf" ];
          };
        };
        legacyPackages = import nixpkgs{
          inherit system;
          overlays = [overlay];
          config = {
            allowUnfreePredicate =
              pkg:
              builtins.elem (inputs.nixpkgs.lib.getName pkg) [
                "segger-jlink"
                "nrfutil"
                "nrfutil-completion"
                "nrfutil-device"
                "nrfutil-trace"
                "nrfutil-ble-sniffer"
                "nrf-udev"
              ];
            segger-jlink.acceptLicense = true;
            permittedInsecurePackages = [
              "segger-jlink-qt4-874"
            ];
          };
        };
        
      in
        {
          devShells.default = legacyPackages.mkShellNoCC{
            packages = with legacyPackages; [
              python3Packages.west
              python3Packages.pyelftools
              python3Packages.pyyaml
              python3Packages.pykwalify
              python3Packages.jsonschema
              python3Packages.canopen
              python3Packages.packaging
              python3Packages.patool
              python3Packages.psutil
              python3Packages.pylink-square
              python3Packages.pyserial
              python3Packages.requests
              python3Packages.semver
              python3Packages.tqdm
              python3Packages.reuse
              python3Packages.spdx-python-model
              esptool
              
              # for ram/rom reports
              python3Packages.anytree
              
              # used by hardenconfig to display the hardening report
              python3Packages.tabulate
              
              # intelhex used by mergehex.py
              python3Packages.intelhex

              cmake
              dtc
              ninja
              gcc_multi

              zephyr-sdk
            ];
          };
        }
    );
}
