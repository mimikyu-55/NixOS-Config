{ pkgs, config, ... }:
{
  # liquid cooling
  environment.systemPackages = [ pkgs.liquidctl pkgs.lm_sensors ];
  services.udev.packages = [ pkgs.liquidctl ];

  systemd.services.liquidctl = {
    description = "Configure Kraken pump and fan curves";
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.liquidctl ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      liquidctl --match kraken initialize
      liquidctl --match kraken set pump speed 70
      liquidctl --match kraken set fan speed 30 25 32 35 35 55 38 80 40 100
    '';
  };

  # air cooling
  boot.extraModulePackages = [ config.boot.kernelPackages.it87 ];
  boot.kernelModules = [ "it87" ];
}