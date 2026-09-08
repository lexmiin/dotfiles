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
  };

  system.primaryUser = currentSystemUser;

  # Lets GUI-launched programs find their config in ~/.config. Nushell on
  # macOS otherwise reads ~/Library/Application Support/nushell.
  launchd.user.envVariables.XDG_CONFIG_HOME = "/Users/${currentSystemUser}/.config";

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
