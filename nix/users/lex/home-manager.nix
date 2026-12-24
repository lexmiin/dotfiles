{
  currentSystemName,
  currentSystemUser,
  currentTheme,
  inputs,
  ...
}: {
  config,
  lib,
  pkgs,
  ...
}: let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  isLinux = pkgs.stdenv.hostPlatform.isLinux;

  homeDirectory =
    if isDarwin
    then "/Users/${currentSystemUser}"
    else "/home/${currentSystemUser}";

  dotfilesPath = "${homeDirectory}/dotfiles";

  inherit (config.lib.file) mkOutOfStoreSymlink;
in {
  # Don't touch this, Home Manager can be updated without changing this value
  home.stateVersion = "26.11";

  home.username = currentSystemUser;
  home.homeDirectory = homeDirectory;

  home.shell.enableShellIntegration = true;
  home.shell.enableNushellIntegration = true;

  home.pointerCursor = lib.mkIf isLinux {
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;

    gtk.enable = true;
    x11.enable = true;
  };

  home.sessionVariables =
    {
      PAGER = "less -FirSwX";
    }
    // lib.optionalAttrs isLinux {
      XCURSOR_SIZE = "24";
      XCURSOR_THEME = "Adwaita";
    };

  home.sessionPath = [
    "${config.xdg.dataHome}/aube/bin"
  ];

  home.shellAliases = {
    g = "git";
    c = "clear";
    q = "exit";
    j = "jj";
    h = "hunk";
    cat = "bat --theme auto:system --theme-dark gruvbox --theme-light GitHub";
    ll = "eza -l -g --icons --group-directories-first";
    lla = "ll -a";
    ".." = "cd ..";
  };

  home.packages = with pkgs;
    [
      jq
      kubectl
      eza
      wget
      awscli2
      tldr
      uv
      just
      hyperfine
      nodejs
      beam29Packages.elixir_1_20
      hunk
      codex
      claude-code
      mergiraf
      rustup
      aube
      pi-coding-agent
    ]
    ++ lib.optionals isDarwin [
      _1password-cli
      coreutils
      gnused
    ]
    ++ lib.optionals isLinux [
      firefox
      ghostty
      swaybg
    ];

  imports = [
    ./home-manager/starship.nix
    ./home-manager/bat.nix
    ./home-manager/fish.nix
    ./home-manager/fnox.nix
    ./home-manager/zoxide.nix
    ./home-manager/tmux.nix
    ./home-manager/fzf.nix
    ./home-manager/gh.nix
    ./home-manager/git.nix
    ./home-manager/ripgrep.nix
    ./home-manager/fd.nix
    ./home-manager/neovim.nix
    ./home-manager/go.nix
    ./home-manager/direnv.nix
    ./home-manager/jujutsu.nix
    ./home-manager/yazi.nix
    ./home-manager/btop.nix
    ./home-manager/delta.nix
    ./home-manager/nushell.nix
    ./home-manager/fuzzel.nix
    ./home-manager/waybar.nix
    ./home-manager/mako.nix
    ./home-manager/polkit.nix
    ./home-manager/swaylock.nix
    ./home-manager/swayidle.nix
  ];

  programs.bash.enable = true;
  programs.zsh.enable = true;

  xdg = {
    enable = true;
    localBinInPath = true;
    configFile.nvim.source = mkOutOfStoreSymlink "${dotfilesPath}/nvim";
    configFile."rex/init.lua".source = mkOutOfStoreSymlink "${dotfilesPath}/rex/init.lua";
    configFile.niri = lib.mkIf isLinux {
      source = mkOutOfStoreSymlink "${dotfilesPath}/niri";
    };
    configFile.ghostty = {
      source = ../../../ghostty;
      recursive = true;
    };
    configFile."ghostty/linux/config" = lib.mkIf isLinux {
      text = ''
        font-size = 12
        keybind = performable:ctrl+c=copy_to_clipboard
        keybind = performable:ctrl+v=paste_from_clipboard
      '';
    };
    configFile."paneru/paneru.toml" = lib.mkIf isDarwin {
      source = mkOutOfStoreSymlink "${dotfilesPath}/paneru/paneru.toml";
    };
    configFile."karabiner/karabiner.json" = lib.mkIf isDarwin {
      source = mkOutOfStoreSymlink "${dotfilesPath}/karabiner/karabiner.json";
    };
  };

  _module.args = {
    inherit
      currentSystemName
      currentSystemUser
      currentTheme
      inputs
      isDarwin
      isLinux
      ;
  };

  programs.home-manager.enable = true;
}
