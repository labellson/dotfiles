{ config, lib, pkgs, ... }:

{
  services.syncthing.settings.devices."Tundra 13 mini" = {
    id = "472BSW5-7SUTFWA-ABZ6A2L-PQGVUME-UMMCIJX-WLSGQPA-DKAWSAT-DK7EAQU";
    autoAcceptFolders = true;
  };
}
