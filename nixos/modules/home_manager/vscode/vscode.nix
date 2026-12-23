{
  pkgs,
  lib,
  ...
}:
{
  programs.vscode = {
    enable = true;

    profiles.default = {
      enableUpdateCheck = false;
      enableExtensionUpdateCheck = false;
      userSettings = {
        "explorer.sortOrder" = "type";
        "explorer.confirmDelete" = false;
        "explorer.confirmDragAndDrop" = false;

        "update.showReleaseNotes" = false;
        "workbench.colorTheme" = "One Monokai";
        "workbench.editor.empty.hint" = "hidden";
        "workbench.secondarySideBar.defaultVisibility" = "hidden";
        "chat.disableAIFeatures" = true;

        "editor.fontFamily" = lib.mkForce "Cascadia Mono, Consolas, 'Courier New', monospace";
        "editor.fontWeight" = 400;
        # "editor.fontLigatures" = "'calt', 'ss01', 'ss02', 'ss03', 'ss04', 'ss05', 'ss06', 'zero', 'onum'";

        "terminal.integrated.fontSize" = 16;
        "terminal.integrated.fontFamily" = "CaskaydiaCove Nerd Font Mono"; # For powershell-10k;
        # Turn off font ligatures in terminal
        "terminal.integrated.fontLigatures.featureSettings" = "\"calt\" off, \"liga\" off";
        "terminal.integrated.cursorStyleInactive" = "line";
        "terminal.integrated.cursorStyle" = "line";
        "terminal.integrated.cursorWidth" = 2;

        "editor.formatOnSave" = true;
        "editor.quickSuggestions" = {
          "comments" = "off";
          "other" = "on";
          "strings" = "off";
        };
        "editor.tabSize" = 4;
        "editor.semanticHighlighting.enabled" = true;
        "debug.onTaskErrors" = "abort";

        "[nix]" = {
          "editor.defaultFormatter" = "jnoortheen.nix-ide";
          "editor.formatOnSave" = true;
          "editor.tabSize" = 2;
        };
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "nixd";
        "nix.serverSettings" = {
          "nixd" = {
            formatting = {
              "command" = [ "nixfmt" ];
            };
            options = {
              "home-manager" = {
                "expr" =
                  "(builtins.getFlake (builtins.toString ./.)).nixosConfigurations.nixos.options.home-manager.users.type.getSubOptions []";
              };
              "nixos" = {
                "expr" = "(builtins.getFlake (builtins.toString ./.)).nixosConfigurations.nixos.options";
              };
            };
            "diagnostic" = {
              "suppress" = [
                "sema-unused-def-lambda-noarg-formal"
              ];
            };
          };
        };
        "nix.hiddenLanguageServerErrors" = [
          "textDocument/definition"
          "textDocument/documentSymbol"
          "textDocument/formatting"
        ];

        "[cpp]" = {
          "editor.formatOnSave" = false;
        };

        "git.openRepositoryInParentFolders" = "always";

        "evenBetterToml.formatter.indentString" = "  ";
        "evenBetterToml.formatter.indentEntries" = true;
        "evenBetterToml.formatter.indentTables" = true;

        "vscord.app.name" = "Visual Studio Code";
        "vscord.status.problems.enabled" = false;
        "vscord.status.image.large.idle.key" =
          "https://cp.filo.party/shareddocs/profile/deadpan01.png?k=GVxT";
        "vscord.status.image.large.notInFile.key" =
          "https://cp.filo.party/shareddocs/profile/deadpan01.png?k=GVxT";

        "python.analysis.typeCheckingMode" = "standard";
      };
      languageSnippets.cpp = lib.importJSON ./cpp.json;
      keybindings = lib.importJSON ./keybindings.json;
      extensions =
        with pkgs.vscode-extensions;
        [
          jnoortheen.nix-ide
          ms-vscode.cpptools-extension-pack
          ms-vscode.cpptools
          mkhl.direnv
          tamasfe.even-better-toml
          aaron-bond.better-comments
          ms-python.python
          ms-python.vscode-pylance
          matthewpi.caddyfile-support
          timonwong.shellcheck
        ]
        ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [
          {
            name = "one-monokai";
            publisher = "azemoh";
            version = "0.5.2";
            sha256 = "lky8hF5h/VIIEecS+zjoTLhyWwWC0axNnIgnkPJAnOA=";
          }
          {
            name = "vscord";
            publisher = "LeonardSSH";
            version = "5.3.9";
            sha256 = "DZlIlxFEI4h5304771yZgQt6FiNVCqgzlH2qe1B1Riw=";
          }
          {
            name = "bash-debug";
            publisher = "rogalmic";
            version = "0.3.9";
            sha256 = "f8FUZCvz/PonqQP9RCNbyQLZPnN5Oce0Eezm/hD19Fg=";
          }
        ];
    };
  };
}
