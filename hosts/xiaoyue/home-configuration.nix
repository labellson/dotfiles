{ config, lib, pkgs, ... }:

{
  imports = [
    ./fish.nix
  ];

  home.packages = with pkgs; [
    pavucontrol

    obsidian
    vlc
    evince

    stremio-linux-shell

    ledger
    hledger
    tradingview
  ];

  specialisation."work".configuration = {
    imports = [
      ../../home-manager/roles/work
    ];
  };
}
