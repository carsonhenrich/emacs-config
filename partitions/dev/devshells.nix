{ pkgs, inputs', config, ... }: {
  default = {
    devshell = {
      startup."init-pre-commit".text = config.pre-commit.installationScript;
      packages = with pkgs; [
        git
        nix-tree
      ] ++ config.pre-commit.settings.enabledPackages;
    };
    env = [
      {
        name = "NIX_CONFIG";
        value = "extra-experimental-features = nix-command flakes";
      }
    ];
  };
}
