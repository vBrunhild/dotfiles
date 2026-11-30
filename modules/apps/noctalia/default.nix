{config, ...}: let
  colors = import ./_colors.nix {inherit config;};
  inherit (config.flake) wrappers;
in {
  perSystem = {pkgs, ...}: {
    wrappers.packages.noctalia = !pkgs.stdenv.hostPlatform.isLinux;
  };

  flake.wrappers.noctalia = {
    config,
    lib,
    pkgs,
    wlib,
    ...
  }: {
    imports = [wlib.modules.default];

    package = lib.mkDefault pkgs.noctalia;

    env.NOCTALIA_CONFIG_HOME = "${placeholder config.outputName}/noctalia-config";

    constructFiles = {
      config = {
        relPath = "noctalia-config/noctalia/config.toml";
        content = builtins.readFile ./config.toml;
      };

      palette = {
        relPath = "noctalia-config/noctalia/palettes/palette.json";
        content = builtins.toJSON colors;
      };
    };
  };

  flake.modules.nixos.noctalia = {
    imports = [wrappers.noctalia.install];
    wrappers.noctalia.enable = true;
  };
}
