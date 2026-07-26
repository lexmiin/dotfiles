{
  pkgs,
  currentSystemUser,
  ...
}: {
  homebrew = {
    enable = true;
    taps = [
      {
        name = "nikitabobko/tap";
        trusted = true;
      }
      {
        name = "slashtable/cask";
        trusted = true;
      }
    ];
    brews = [
      "mas"
    ];
    casks = [
      "ghostty"
      "raycast"
      "1password"
      "karabiner-elements"
      "aerospace"
      "spotify"
      "orbstack"
      "firefox"
      "telegram"
      "slack"
      "slashtable"
      "httpie-desktop"
      "the-unarchiver"
      "thaw"
      "iina"
      "chatgpt"
      "openlogi"
    ];
    masApps = {
      "Wipr" = 1320666476;
      "Parcel" = 639968404;
    };
  };

  system.primaryUser = currentSystemUser;

  services.tailscale.enable = true;

  services.openssh.enable = true;
  services.openssh.extraConfig = ''
    PasswordAuthentication no
    KbdInteractiveAuthentication no
  '';

  users.users.${currentSystemUser} = {
    home = "/Users/${currentSystemUser}";
    shell = pkgs.fish;
  };
}
