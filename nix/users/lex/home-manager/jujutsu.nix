{...}: {
  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        email = "hello@lexunix.me";
        name = "Lex Miin";
      };
      aliases = {
        tug = [
          "bookmark"
          "move"
          "--from"
          "closest_bookmark(@-)"
          "--to"
          "@-"
        ];
        d = ["diff"];
        retrunk = ["rebase" "--onto" "trunk()"];
        gp = ["git" "push"];
        gf = ["git" "fetch"];
      };
      revset-aliases = {
        "closest_bookmark(to)" = "heads(::to & bookmarks())";
        "today_mine()" = "mine() & author_date(after:\"yesterday 23:59\")";
      };
      merge-tools = {
        diffconflicts = {
          program = "nvim";
          merge-tool-edits-conflict-markers = true;
          merge-args = [
            "-c"
            "let g:jj_diffconflicts_marker_length=$marker_length"
            "-c"
            "JJDiffConflicts!"
            "$output"
            "$base"
            "$left"
            "$right"
          ];
        };
      };
      ui = {
        default-command = "log";
        pager = [
          "hunk"
          "pager"
        ];
        diff-formatter = ":git";
        diff-instructions = false;
        diff-editor = [
          "nvim"
          "-c"
          "HunkDiffEditor $left $right $output"
        ];
      };
    };
  };
}
