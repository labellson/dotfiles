{ config, lib, pkgs, ... }:

{
  services.ollama = {
    enable = true;
    acceleration = "vulkan";
    environmentVariables = {
      OLLAMA_CONTEXT_LENGTH = "65536";
    };
  };
}
