{ config, lib, pkgs, vars, ... }:


{
  sops.secrets."mealie_base_url" = {};
  sops.secrets."mealie_api_key" = {};
}
