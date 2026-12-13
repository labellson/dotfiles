{ config, lib, pkgs, dlsFuncs, ... }:

let
  makeLink = dlsFuncs.makeLink config.lib.file.mkOutOfStoreSymlink;
in
{
  services.darkman.enable = true;

  home.packages = with pkgs; [
    # one of the scripts uses dconf
    dconf
  ];

  xdg.configFile."darkman/config.yaml".source = makeLink "darkman/config/darkman/config.yaml";
  xdg.dataFile = {
    "darkman" = {
      source = makeLink "darkman/local/share/darkman";
      recursive = true;
    };
    "dark-mode.d" = {
      source = makeLink "darkman/local/share/dark-mode.d";
      recursive = true;
    };
    "light-mode.d" = {
      source = makeLink "darkman/local/share/light-mode.d";
      recursive = true;
    };
  };

  # darkman home manager unit BindsTo=graphical-session.target. Apparently this
  # triggers the unit to run before WAYLAND_DISPLAY or NIRI_SOCKET is set.
  # Therefore it makes it fail
  systemd.user.services.darkman.Unit.BindsTo = lib.mkForce [ ];

  # darkman home manager sometimes starts before the graphical-sessionl.target.
  # Apparently this triggers the unit to run before WAYLAND_DISPLAY or
  # NIRI_SOCKET is set. Therefore it makes it fail. Ordering after the target
  # ensures the environment is already imported.
  systemd.user.services.darkman.Unit.After = [ "graphical-session.target" ];

  # With lingering enabled, darkman can be D-Bus activated (e.g. via the
  # portal) before logging in, so it would run forever without NIRI_SOCKET or
  # WAYLAND_DISPLAY. Refuse to start outside a graphical session; PartOf +
  # WantedBy restarts it with a fresh environment on every session.
  systemd.user.services.darkman.Unit.Requisite = [ "graphical-session.target" ];
}
