{ config, lib, pkgs, ... }:

{
  programs.pi-coding-agent = {
    enable = true;
    configDir = "${config.xdg.configHome}/pi/agent";
    mutableSettings = true;
  };
}
