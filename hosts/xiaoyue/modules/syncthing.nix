{ config, lib, pkgs, ... }:

{
  imports = [
    ../../../home-manager/modules/syncthing
    ../../../home-manager/modules/syncthing/devices/abyssal.nix
    ../../../home-manager/modules/syncthing/devices/lelypop.nix
    ../../../home-manager/modules/syncthing/devices/nostromo.nix
    ../../../home-manager/modules/syncthing/devices/taiga-s6-lite.nix
    ../../../home-manager/modules/syncthing/devices/tundra-13-mini.nix
  ];
}
