{ config, lib, pkgs, ... }:

{
  services.syncthing.settings.devices."Taiga S6 Lite" = {
    id = "PCTAJAA-AIH4CCZ-PDUPFE7-RMYU2AE-SSQTFLO-Q3IQZEW-H7OCH47-JVILIQH";
    autoAcceptFolders = true;
  };
}
