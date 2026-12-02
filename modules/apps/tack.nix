{inputs, ...}: {
  flake.modules.nixos.tack = {pkgs, ...}: let
    tack = inputs.tack.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in {
    environment.systemPackages = [tack];
  };
}
