{config, ...}: {
  flake.modules.nixos.cli = {
    imports = with config.flake.modules.nixos; [
      atlas
      bat
      bitbucket-cli
      boring
      bottom
      claude
      dbhub
      cli-tools
      delta
      dev-tools
      direnv
      git
      gnupg
      inspect
      jujutsu
      neovim
      nh
      nix-ld
      nushell
      openssh
      pi
      playwright-cli
      podman
      rea
      ripgrep
      sem
      ssh
      tuicr
      usql
      zellij
      zoxide
    ];
  };
}
