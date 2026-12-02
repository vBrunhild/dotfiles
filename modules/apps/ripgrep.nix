{config, ...}: let
  inherit (config.flake) wrappers;
in {
  flake.wrappers.ripgrep = {wlib, ...}: {
    imports = [wlib.wrapperModules.ripgrep];

    settings = {
      smart-case = true;
      hidden = true;
      no-require-git = true;
    };

    ignores = ''
      .git/
      .jj/
    '';
  };

  flake.modules.nixos.ripgrep = {
    imports = [wrappers.ripgrep.install];
    wrappers.ripgrep.enable = true;
  };
}
