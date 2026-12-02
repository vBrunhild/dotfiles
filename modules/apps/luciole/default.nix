{
  inputs,
  config,
  ...
}: let
  colors = import ./_colors.nix {inherit config;};
  inherit (config.meta) username;
in {
  flake.modules.nixos.luciole = {pkgs, ...}: {
    hjem = {
      extraModules = [inputs.luciole.hjemModules.default];
      users.${username} = {
        programs.luciole = {
          enable = true;
          settings = ./config.toml;
        };

        files.".config/luciole/colors.toml".source =
          (pkgs.formats.toml {}).generate "luciole-colors.toml" colors;
      };
    };

    services.gvfs.enable = true;
  };
}
