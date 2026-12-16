{ config, pkgs, pkgsUnstable, lib, dlsFuncs, ... }:

{
  imports = [
    ./home-configuration.nix

    ./modules/syncthing.nix

    ../../home-manager/modules/tinty
    ../../home-manager/modules/llm
    ../../home-manager/modules/i18n.nix
    ../../home-manager/modules/voxtype.nix
    ../../home-manager/modules/nh.nix
    ../../home-manager/modules/yazi.nix
    ../../home-manager/modules/darkman.nix
    ../../home-manager/modules/tailscale.nix
    ../../home-manager/modules/fonts.nix
    ../../home-manager/modules/anki.nix
    ../../home-manager/modules/sops.nix

    ../../home-manager/roles/desktop
    ../../home-manager/roles/firefox
    ../../home-manager/roles/emacs
    ../../home-manager/roles/developer
    ../../home-manager/roles/work
  ];

  gtk = {
    enable = true;
    theme = {
        package = pkgs.adw-gtk3;
        name = "adw-gtk3";
    };
  };
}
