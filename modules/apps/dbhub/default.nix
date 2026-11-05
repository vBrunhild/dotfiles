{inputs, ...}: let
  dbhub = pkgs: pkgs.callPackage ./_package.nix {src = inputs.dbhub;};
in {
  perSystem = {pkgs, ...}: {
    packages.dbhub = dbhub pkgs;
  };

  flake.modules.nixos.dbhub = {pkgs, ...}: {
    environment.systemPackages = [(dbhub pkgs)];
  };
}
