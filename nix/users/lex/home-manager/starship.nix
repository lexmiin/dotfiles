{...}: {
  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    enableNushellIntegration = true;
    settings = {
      add_newline = true;
      format = "$all$vcs$sudo$cmd_duration$line_break$jobs$battery$time$status$container$netns$os$shell$character";
      vcs = {
        order = ["jj" "git"];
      };
      username = {
        show_always = true;
      };
      golang = {
        symbol = " ";
        style = "bold blue";
      };
      package = {
        disabled = true;
      };
      docker_context = {
        disabled = true;
      };
      nix_shell = {
        disabled = true;
      };
      # Let vcs render Git modules without also showing them through $all.
      git_branch = {
        disabled = true;
      };
      git_status = {
        disabled = true;
      };
      git_commit = {
        disabled = true;
      };
      git_state = {
        disabled = true;
      };
      git_metrics = {
        disabled = true;
      };
      python = {
        python_binary = [["uv" "run" "python"] "python3"];
      };
    };
  };
}
