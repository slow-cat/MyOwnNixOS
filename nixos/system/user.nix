{ pkgs, ... }:

{
  users.users.moamoa = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "render"
      "audio"
      "dialout"
    ];
    initialPassword = "moamoa";
    shell = pkgs.zsh;
  };

  programs.zsh = {
    enable = true;
    shellInit = ''
      if [[ $USER == moamoa ]]; then
        export ZDOTDIR="$HOME/.config/zsh"
      fi
    '';
  };
}
