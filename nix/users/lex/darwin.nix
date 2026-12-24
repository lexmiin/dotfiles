{
  pkgs,
  currentSystemUser,
  ...
}: {
  homebrew = {
    enable = true;
    taps = [
      {
        name = "anomalyco/tap";
        trusted = true;
      }
    ];
    brews = [
      "paneru"
    ];
    casks = [
      "ghostty"
      "raycast"
      "1password"
      "karabiner-elements"
      "spotify"
      "orbstack"
      "firefox"
      "telegram"
      "slack"
      "httpie-desktop"
      "the-unarchiver"
      "thaw"
      "iina"
      "chatgpt"
      "claude"
      "claude-duet"
      "openlogi"
      "hex"
    ];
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
