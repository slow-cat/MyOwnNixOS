{ lib, pkgs, ... }:

let
  ssh = if builtins.pathExists /etc/nixos/zed_ssh.nix then import /etc/nixos/zed_ssh.nix else { };
  helixTypos = import ../helix/languages/typos.nix { inherit pkgs; };
  helixVale = import ../helix/languages/vale.nix { inherit pkgs; };
  languageConfiguration = import ./languages { inherit lib pkgs; };
  commonLanguageServers = import ./common-language-servers.nix {
    inherit helixTypos helixVale;
  };
in
{
  programs.zed-editor = {
    enable = true;
    mutableUserSettings = false;
    mutableUserKeymaps = false;

    extensions = [
      "catppuccin"
      "nix"
      "toml"
      "typos"
      "vale"
    ];

    extraPackages = [
      pkgs.nixd
      pkgs.nixfmt
      pkgs.taplo
    ]
    ++ helixTypos.packages
    ++ helixVale.packages;

    userSettings = import ./settings.nix { inherit pkgs; } // {
      ssh_connections = ssh.userSettings.ssh_connections;
      languages = languageConfiguration.languages;
      lsp = commonLanguageServers // languageConfiguration.lsp;
    };

    userKeymaps = import ./keymaps.nix;
  };
}
