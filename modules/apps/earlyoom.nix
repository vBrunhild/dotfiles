{
  flake.modules.nixos.earlyoom = {
    services.earlyoom = {
      enable = true;
      enableNotifications = true;
    };
  };
}
