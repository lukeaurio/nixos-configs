{...}: {
  flake.modules.nixos.peripherals = {pkgs, ...}: {
    services = {
      xserver.xkb.layout = "us";
      fwupd = {
        enable = true;
        extraRemotes = ["lvfs-testing"];
        uefiCapsuleSettings.DisableCapsuleUpdateOnDisk = true;
      };
      printing = {
        enable = true;
        cups-pdf.enable = true;
        drivers = with pkgs; [
          cups-filters
          cups-browsed
          canon-cups-ufr2
          cnijfilter2
        ];
      };
      udev = {
        packages = with pkgs; [
          platformio-core.udev
          openocd
          via
        ];
        extraRules = ''
          KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{serial}=="*vial:f64c2b3c*", MODE="0660", GROUP="users", TAG+="uaccess", TAG+="udev-acl"
        '';
      };
    };
    environment.systemPackages = with pkgs; [
      libspnav
      spacenavd
      spnavcfg
      via
      vial
    ];
    hardware = {
      bluetooth = {
        enable = true;
        powerOnBoot = true;
      };
      flipperzero.enable = true;
      keyboard.qmk.enable = true;
      sane = {
        enable = true;
        extraBackends = [pkgs.hplipWithPlugin];
      };
      sensor.iio.enable = true;
      spacenavd.enable = true;
    };

    virtualisation.docker = {
      enable = true;
      rootless = {
        enable = true;
        setSocketVariable = true;
      };
    };
  };
}
