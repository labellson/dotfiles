{ config, lib, pkgs, ... }:

{
  services.syncthing = {
    enable = true;
    tray.enable = true;
    settings.folders = {
      "my-notes" = {
        path = "/home/${config.home.username}/syncthing/my-notes";
        devices = [ "Taiga S6 Lite" "Tundra 13 mini" "Abyssal" "Nostromo" ];
      };
      "my-finance" = {
        path = "/home/${config.home.username}/syncthing/my-finance";
        devices = [ "Taiga S6 Lite" "Tundra 13 mini" "Abyssal" "Nostromo" ];
      };
    };
  };
}
