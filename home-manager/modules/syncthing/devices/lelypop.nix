{ config, lib, pkgs, ... }:

{
  services.syncthing.settings.devices."lelypop" = {
    id = "R4BQJGA-UOIZFVA-JGS3UQY-M35JB57-3MXTPEV-BPLCLI4-3DRSV4N-I6RG2AC";
    autoAcceptFolders = true;
  };
}
