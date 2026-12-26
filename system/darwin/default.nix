{ config
, pkgs
, self
, homebrew-core
, homebrew-cask
, ...
}:

{
  networking = {
    hostName = "mac";
    localHostName = "mac";
    computerName = "mac";
  };

  system.primaryUser = "taavi";

  users.users."taavi".home = "/Users/taavi";

  nixpkgs.config.allowUnfree = true;
  nixpkgs.hostPlatform = "aarch64-darwin";

  # gitstatus's libgit2 fork (used by powerlevel10k) fails to build with Clang 23.
  # Drop this once nixpkgs builds it again.
  nixpkgs.overlays = [
    (final: prev: {
      gitstatus = prev.gitstatus.override {
        callPackage = path: args:
          (prev.callPackage path args).overrideAttrs (old: {
            env = (old.env or { }) // {
              NIX_CFLAGS_COMPILE = toString [
                (old.env.NIX_CFLAGS_COMPILE or "")
                "-Wno-error=incompatible-pointer-types"
              ];
            };
          });
      };
    })
  ];

  environment.systemPackages = with pkgs; [
    ghostty-bin
    neovide
    proton-vpn
    _1password-gui
    obsidian
    spotify
    discord
    claude-code
    codex
    aerospace
    jankyborders
    kitty
    protonmail-desktop
    brave
  ];

  launchd.user.agents.jankyborders = {
    serviceConfig = {
      ProgramArguments = [
        "${pkgs.jankyborders}/bin/borders"
        "active_color=glow(0xffd0bcff)"
        "inactive_color=0xff494d64"
        "width=5.0"
      ];
      RunAtLoad = true;
      KeepAlive = true;
      StandardOutPath = "/tmp/jankyborders.out.log";
      StandardErrorPath = "/tmp/jankyborders.err.log";
    };
  };

  nix-homebrew = {
    enable = true;
    enableRosetta = true;
    user = "taavi";
    taps = {
      "homebrew/homebrew-core" = homebrew-core;
      "homebrew/homebrew-cask" = homebrew-cask;
    };
    mutableTaps = false;
  };

  homebrew = {
    enable = true;
    taps = builtins.attrNames config.nix-homebrew.taps;
    casks = [
      "zed"
      "karabiner-elements"
    ];
    masApps = {
      "WhatsApp" = 310633997;
    };
    onActivation.cleanup = "zap";
    onActivation.autoUpdate = true;
    onActivation.upgrade = true;
  };

  system.defaults = {
    dock = {
      autohide = true;
      orientation = "left";
    };
  };

  nix.settings.experimental-features = "nix-command flakes";

  programs.zsh.enable = true;

  system.configurationRevision = self.rev or self.dirtyRev or null;

  system.stateVersion = 6;
}
