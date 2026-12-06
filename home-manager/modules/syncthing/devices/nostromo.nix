{ config, lib, pkgs, ... }:

{
  services.syncthing.settings.devices."Nostromo" = {
    id = "TCJDGZ4-BQEHS4D-JIIT4TF-SG7GRWH-QPVH2HT-DNWY6B6-ST77S5M-SIFLUQV";
    autoAcceptFolders = true;
  };
}
