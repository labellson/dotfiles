{ config, lib, pkgs, ... }:

{
  home.packages = with pkgs; [
    (python314.withPackages(ps: with ps; [
      requests ipython
      # needed by noctalia wallpaper depth plugin
      numpy onnxruntime pillow
    ]))
    uv
  ];
}
