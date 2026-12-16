{ config, lib, pkgs, inputs, vars, privateWorkConfig,... }:

let
  workSecretsPath = builtins.toString inputs.nix-work-secrets;
in
{
  sops.secrets."tp_pat_token" = {
    sopsFile = "${workSecretsPath}/secrets/home-manager.yaml";
  };

  home.sessionVariables = {
    TP_URL = "${privateWorkConfig.tp_url}";
    TP_PAT_TOKEN_FILE = config.sops.secrets."tp_pat_token".path;
    TP_DEFAULT_PROJECT = "${privateWorkConfig.tp_default_project}";
    TP_DEFAULT_TEAM = "${privateWorkConfig.tp_default_team}";
    TP_DEFAULT_EPIC = "${privateWorkConfig.tp_default_epic}";
  };
}
