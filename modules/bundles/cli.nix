{config, ...}: {
  flake.modules.nixos.cli = {
    imports = with config.flake.modules.nixos; [
      atlas
      bat
      bitbucket-cli
      boring
      bottom
      cli-tools
      dev-tools
      direnv
      git
      gnupg
      jujutsu
      neovim
      nh
      nix-ld
      nushell
      open-code-review
      openssh
      pi
      playwright-cli
      podman
      ripgrep
      sem
      ssh
      tack
      tuicr
      usql
      zellij
      zoxide
    ];
  };
}
