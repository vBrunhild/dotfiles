{inputs, ...}: {
  flake.modules.nixos.sem = {pkgs, ...}: let
    sem = inputs.sem.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in {
    environment.systemPackages = [
      (sem.overrideAttrs {dontCargoUseSystemLibs = true;})
    ];
  };
}
