{ config, lib, pkgs, ... }:

{
  imports = [
    ./env.nix
  ];

  home.packages = with pkgs; [
    pgcli

    databricks-cli
    azure-cli

    teams-for-linux
    snx-rs
  ];
}
