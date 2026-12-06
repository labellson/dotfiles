{ config, lib, pkgs, ... }:

{
  services.syncthing.settings.devices."xiaoyue" = {
    id = "CPO2CMP-Z3HRC3I-UXOPGBE-TPR53NL-XZ2WGSY-PVFP6RS-GBCJFOY-WQN2YQZ";
    autoAcceptFolders = true;
  };
}
