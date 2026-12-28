{ config, ... }:
{
  # services.kdeconnect.enable = true;
  programs.kdeconnect = {
    enable = true;
    openFirewall = config.programs.kdeconnect.enable;
  };
}
