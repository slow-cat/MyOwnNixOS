{
  _module.args.host = {
    isQemu = false;
  }
  // (if builtins.pathExists /etc/nixos/host.nix then import /etc/nixos/host.nix else { });

  imports = [
    /etc/nixos/hardware-configuration.nix
    ./system
    ./modules/stylix.nix
    ./modules/ironbar
    ./modules/niri
    ./modules/vale.nix
    ./modules/latex.nix
    ./modules/kdeconnect.nix
    ./home/home.nix
    ./modules/moonlight.nix
  ]
  ++ [ ./modules/steam.nix ];
  services.udev.extraHwdb = ''
    # USB HID: Keyboard Caps Lock (usage page 0x07, usage 0x39).
    evdev:input:b0003v04F3p0C5B*
      KEYBOARD_KEY_70039=leftctrl
  '';
  fileSystems."/".options = [
    "compress=zstd:3"
    "noatime"
  ];
}
