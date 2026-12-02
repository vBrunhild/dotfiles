{
  flake.modules.nixos.printing = {pkgs, ...}: {
    environment.systemPackages = [pkgs.hplipWithPlugin];

    services.printing = {
      enable = true;
      drivers = [pkgs.hplipWithPlugin];
    };
  };
}
