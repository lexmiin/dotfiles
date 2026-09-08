{...}: {
  programs.nushell = {
    enable = true;

    settings = {
      edit_mode = "vi";
      show_banner = false;
      highlight_resolved_externals = true;

      status_line.signature = false;

      cursor_shape = {
        vi_insert = "line";
        vi_normal = "block";
      };

      completions = {
        algorithm = "fuzzy";
        case_sensitive = false;
      };
    };

    # Starship clears PROMPT_INDICATOR but not the vi mode ones.
    environmentVariables = {
      PROMPT_INDICATOR_VI_INSERT = "";
      PROMPT_INDICATOR_VI_NORMAL = "";
    };
  };

  programs.carapace = {
    enable = true;
    enableBashIntegration = false;
    enableFishIntegration = false;
    enableZshIntegration = false;
  };
}
