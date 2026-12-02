{config, ...}: {
  flake.modules.nixos.base = {
    imports = with config.flake.modules.nixos; [
      agenix
      console
      cursor
      fonts
      gtk
      hjem
      home-manager
      locale
      nix
      qt
      users
    ];
  };
}
