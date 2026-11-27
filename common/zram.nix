{
  config,
  pkgs,
  lib,
  ...
}: {
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 250;
  };
}
