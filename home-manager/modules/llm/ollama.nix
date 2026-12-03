{ config, lib, pkgs, ... }:

{
  services.ollama = {
    enable = true;
    acceleration = "vulkan";
  };
}
