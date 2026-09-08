{...}: {
  programs.nushell = {
    enable = true;

    settings = {
      edit_mode = "vi";
      show_banner = false;
      highlight_resolved_externals = true;
    };

    # Starship clears PROMPT_INDICATOR but not the vi mode ones.
    environmentVariables = {
      PROMPT_INDICATOR_VI_INSERT = "";
      PROMPT_INDICATOR_VI_NORMAL = "";
    };
  };
}
