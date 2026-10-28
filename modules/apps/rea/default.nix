{inputs, ...}: let
  rea = pkgs: pkgs.callPackage ./_package.nix {src = inputs.rea;};
in {
  perSystem = {pkgs, ...}: {
    packages.rea = rea pkgs;
  };

  flake.modules.nixos.rea = {pkgs, ...}: {
    environment.systemPackages = [(rea pkgs)];
  };
}
