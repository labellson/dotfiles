{ config, lib, pkgs, ... }:

{
  imports = [
    ./fish.nix
  ];

  home.packages = with pkgs; [
    pavucontrol

    chromium
    obsidian
    vlc
    evince

    thunar

    go-grip # grip markdown preview
    pandoc
    texliveFull
    xan
  ];
}
