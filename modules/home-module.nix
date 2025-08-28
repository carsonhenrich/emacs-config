# Copyright (C) 2023-2025 Akira Komamura
# SPDX-License-Identifier: MIT

# Provide nixpkgs overlay from this config repository
{ overlays
, lib-makeConfig
}:
{ config
, lib
, pkgs
, ...
}:
let
  inherit (lib) types;
  inherit (lib-makeConfig) makeConfig filterReadme archiveFilter earlyFilter earlySelector featureFilter;

  cfg = config.programs.emacs-twist;

  pkgs' = pkgs.extend (lib.composeManyExtensions overlays);

  java-debug-plugin =
    pkgs.runCommand "java-debug-plugin.jar"
      {
        propagatedBuildInputs = [
          pkgs.vscode-extensions.vscjava.vscode-java-debug
        ];
      }
      ''
        jar=$(find ${pkgs.vscode-extensions.vscjava.vscode-java-debug}/share/vscode/extensions/vscjava.vscode-java-debug/server -name "*.jar")

        ln -s "$jar" $out
      '';
in
{
  options = {
    programs.emacs-twist.settings = {
      extraFeatures = lib.mkOption {
        type = types.listOf types.str;
        description = "List of options";
        default = [ ];
      };

      enableJava = lib.mkEnableOption "Enable Java debugging support";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.emacs-twist = {
      emacsclient.enable = true;
      directory = ".local/share/emacs";
      earlyInitFile = pkgs.writeText "early-init.el" (filterReadme [
        archiveFilter
        earlySelector
        (featureFilter cfg.settings.extraFeatures)
      ]);
      createInitFile = true;
      config = makeConfig {
        pkgs = pkgs';
        features = cfg.settings.extraFeatures;
      };
      serviceIntegration.enable = lib.mkDefault true;
      createManifestFile = true;
    };

    home.file.${cfg.directory + "/java-debug-plugin.jar"} = lib.mkIf cfg.settings.enableJava {
      source = java-debug-plugin;
    };

    # Font families used in my Emacs config
    fonts.packages = with pkgs.nerd-fonts; [
      iosevka
      iosevka-term
      iosevka-term-slab
      noto-fonts-emoji
      symbola
    ];

    # Generate a desktop file for emacsclient
    services.emacs.client.enable = cfg.serviceIntegration.enable;
  };
}
