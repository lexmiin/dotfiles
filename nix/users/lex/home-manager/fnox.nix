{
  config,
  lib,
  pkgs,
  ...
}: {
  home.packages = [pkgs.fnox];

  home.sessionVariables.FNOX_AGE_KEY_FILE = "${config.home.homeDirectory}/.ssh/id_ed25519";

  programs.fish.interactiveShellInit = ''
    ${lib.getExe pkgs.fnox} activate fish | source
  '';

  programs.zsh.initContent = lib.mkOrder 851 ''
    eval "$(${lib.getExe pkgs.fnox} activate zsh)"
  '';

  # The activation wraps fnox in a custom command, which hides it from the
  # external completer. `@complete external` hands its completion back.
  programs.nushell.extraConfig = ''
    source ${
      pkgs.runCommand "fnox-nushell-config.nu" {} ''
        ${lib.getExe pkgs.fnox} activate nu \
          | sed 's/^def --env --wrapped fnox /@complete external\n&/' > "$out"
        grep -q '^@complete external' "$out"
      ''
    }
  '';
}
