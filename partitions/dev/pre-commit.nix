{ pkgs, ... }: {
  settings = {
    addGcRoot = true;
    excludes = [
      ".envrc"
      ".github/.*"
      ".direnv/.*"
    ];
    # See https://pre-commit.com/#confining-hooks-to-run-at-certain-stages
    default_stages = [ "pre-commit" ];
    hooks = {
      ripsecrets.enable = true;
      statix = {
        enable = true;
        excludes = [ ".direnv" ];
      };

      conform = {
        enable = true;
        stages = [ "pre-push" ];
      };
      reuse = {
        enable = true;
        stages = [ "pre-push" ];
      };
      typos = {
        enable = true;
        settings = {
          diff = true;
          format = "brief";
          locale = "en-us";
          ignored-words = [
            "calibre"
            "proced"
            "gud"
          ];
        };
      };
      treefmt = {
        enable = true;
        excludes = [
          "README\.org"
          "REUSE\.toml"
          "src/recipes/.*"
          "src/\.lock/.*"
          ".*\.lisp"
        ];
        settings.formatters = with pkgs; [
          nixpkgs-fmt
          shfmt
          prettier
        ];
      };
    };
  };
}
