{ config, lib, pkgs, inputs, vars, ... }:

let
  secretsPath = builtins.toString inputs.nix-secrets;
in
{
  imports = [
    inputs.sops-nix.homeManagerModules.sops
  ];

  sops = {
    defaultSopsFile = "${secretsPath}/secrets/home-manager.yaml";

    age = {
      keyFile = "/home/${vars.user}/.config/sops/age/home-manager.txt";
      generateKey = false;
    };
  };
}
