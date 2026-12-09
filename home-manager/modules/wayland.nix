{ config, lib, pkgs, dlsFuncs, ... }:

# TODO: how could I pass this helper functions to other modules??
let
  mkSymlink = dlsFuncs.mkSymlink config.lib.file.mkOutOfStoreSymlink;
  confLinks = lib.mergeAttrsList (
    lib.map mkSymlink [
      "kanshi/config"
      "fuzzel/fuzzel.ini"
    ]
  );
in
{
  home.sessionVariables = {
    # fix issues with electron apps in wayland
    NIXOS_OZONE_WL = "1";
  };

  services.kanshi.enable = true;

  # TODO: Does not work completely. I might delete it
  # persist clipboard globally in wayland
  # services.wl-clip-persist.enable = true;

  # clipboard history manager
  services.cliphist.enable = true;

  programs = {
    fuzzel.enable = true;
    imv.enable = true;
  };

  xdg.configFile = confLinks;

  home.packages = with pkgs; [
    # swaybg
    wdisplays
    xwayland-satellite
    # although is called this way, it provides pulseaudio-control to control
    # pulseaudio from any statusbar
    polybar-pulseaudio-control
    # needed to mirror the screen
    wl-mirror
    # command line copy/paste utilities for wayland
    wl-clipboard
  ];
}
