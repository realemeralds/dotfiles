{
  inputs,
  pkgs,
  lib,
  ...
}:
let
  mkPluginUrl = id: "https://addons.mozilla.org/firefox/downloads/latest/${id}/latest.xpi";

  mkLockedAttrs = builtins.mapAttrs (
    _: value: {
      Value = value;
      Status = "locked";
    }
  );

  mkExtensionEntry =
    {
      id,
      pinned ? false,
    }:
    let
      base = {
        install_url = mkPluginUrl id;
        installation_mode = "force_installed";
      };
    in
    if pinned then base // { default_area = "navbar"; } else base;

  mkExtensionSettings = builtins.mapAttrs (
    _: entry: if builtins.isAttrs entry then entry else mkExtensionEntry { id = entry; }
  );
in
{
  # Imports are in configuration.nix
  imports = [
    # inputs.zen-browser.homeModules.twilight
    # or inputs.zen-browser.homeModules.beta
    # or inputs.zen-browser.homeModules.twilight-official
  ];

  # Most settings are not kept here, but are stored with Firefox Sync.
  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;

    policies = {
      DisableAppUpdate = true;
      DisableFeedbackCommands = true;
      DisableFirefoxStudies = true;
      DisablePocket = true;
      DisableTelemetry = true;
      DontCheckDefaultBrowser = true;
      EnableTrackingProtection = {
        Value = true;
        Locked = true;
        Cryptomining = true;
        Fingerprinting = true;
      };
      Preferences = mkLockedAttrs {
        "browser.aboutConfig.showWarning" = false;
      };
      ExtensionSettings = mkExtensionSettings {
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = mkExtensionEntry {
          id = "bitwarden-password-manager";
          pinned = true;
        };
        "uBlock0@raymondhill.net" = mkExtensionEntry {
          id = "ublock-origin";
          pinned = true;
        };
        # "vpn@proton.ch" = mkExtensionEntry {
        #   id = "proton-vpn-firefox-extension ";
        #   pinned = true;
        # };
        "moz-addon-prod@7tv.app" = "7tv-extension";
        "{74145f27-f039-47ce-a470-a662b129930a}" = "clearurls";
        "{36bdf805-c6f2-4f41-94d2-9b646342c1dc}" = "export-cookies-txt";
        "jid1-KKzOGWgsW3Ao4Q@jetpack" = "i-dont-care-about-cookies";
        "sponsorBlocker@ajay.app" = "sponsorblock";
        "firefox@tampermonkey.net" = "tampermonkey";
      };
    };
    profiles.default = {
      settings = {
        "zen.view.compact.enable-at-startup" = false;
        "zen.view.compact.hide-toolbar" = true;
        "zen.view.compact.toolbar-flash-popup" = true;
        "zen.view.grey-out-inactive-windows" = false;
        "zen.view.use-single-toolbar" = false;
        "zen.welcome-screen.seen" = true;
        "zen.workspaces.continue-where-left-off" = true;

        # Zen Mod Settings
        "theme.custom_uifont.custom" = "Cascadia Code NF";
        "theme.custom_uifont.default" = "Custom";
        "theme.custom_uifont.shadow" = "none";
        "psu.tab_title_fixes.font_size" = "13px";
        "psu.tab_title_fixes.pending_opacity" = "0.55";
      };

      mods = [
        "e74cb40a-f3b8-445a-9826-1b1b6e41b846" # Custom uiFont
        "7190e4e9-bead-4b40-8f57-95d852ddc941" # Tab Title Fixes
      ];

      # keyboardShortcutsVersion = 20; # removed in 1.24b.
      keyboardShortcuts = [
        {
          id = "zen-compact-mode-toggle";
          key = "c";
          modifiers = {
            control = true;
            alt = true;
          };
        }
      ];

      search = {
        force = true; # Enforce declared search engines on each rebuild
        default = "google";
        privateDefault = "ddg";
        order = [
          "google"
          "Github"
          "ddg"
          "NixOS Packages"
          "NixOS Options"
          "NixOS Wiki"
          "Home Manager"
          "Noogle"
        ];
        engines =
          let
            nix-icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            github-icon = "https://github.com/favicon.ico";
          in
          {
            "FMHY" = {
              urls = [ { template = "https://fmhy.net/?q={searchTerms}"; } ];
              icon = "https://fmhy.net/fmhy.ico";
              definedAliases = [
                "@fmhy"
                "@f"
              ];
            };
            "NixOS Packages" = {
              urls = [
                {
                  template = "https://search.nixos.org/packages";
                  params = [
                    {
                      name = "type";
                      value = "packages";
                    }
                    {
                      name = "query";
                      value = "{searchTerms}";
                    }
                  ];
                }
              ];
              icon = nix-icon;
              definedAliases = [
                "@np"
                "@nixpkgs"
              ];
            };
            "NixOS Options" = {
              urls = [
                {
                  template = "https://search.nixos.org/options";
                  params = [
                    {
                      name = "type";
                      value = "packages";
                    }
                    {
                      name = "query";
                      value = "{searchTerms}";
                    }
                  ];
                }
              ];
              icon = nix-icon;
              definedAliases = [
                "@no"
                "@nixopts"
              ];
            };
            "NixOS Wiki" = {
              urls = [ { template = "https://wiki.nixos.org/w/index.php?search={searchTerms}"; } ];
              icon = nix-icon;
              updateInterval = 24 * 60 * 60 * 1000; # every day
              definedAliases = [ "@nw" ];
            };
            "Home Manager" = {
              urls = [ { template = "https://home-manager-options.extranix.com/?query={searchTerms}"; } ];
              icon = "https://home-manager-options.extranix.com/images/favicon.png";
              definedAliases = [
                "@hm"
                "@home"
              ];
            };
            "Noogle" = {
              urls = [ { template = "https://noogle.dev/q?term={searchTerms}"; } ];
              icon = nix-icon;
              updateInterval = 24 * 60 * 60 * 1000;
              definedAliases = [
                "@noogle"
                "@ng"
              ];
            };
            "Github" = {
              name = "GitHub";
              urls = [ { template = "https://github.com/search?q={searchTerms}"; } ];
              icon = github-icon;
              definedAliases = [
                "@gh"
                "@github"
              ];
            };
            google.metaData.alias = "@g"; # builtin engines only support specifying one additional alias

            # Hide existing stuff (who uses bing LOLLLLLL)
            bing.metaData.hidden = true;
            ebay.metaData.hidden = true;
          };
      };

      pinsForce = true;
      pinsForceAction = "demote";
      spacesForce = true; # Delete spaces not declared here
      spaces = {
        "Space 1" = {
          position = 1000;
          pins."WhatsApp" = {
            url = "https://web.whatsapp.com/";
            position = 100;
          };
          pins."Email" = {
            url = "https://mail.google.com/mail/u/0/";
            position = 101;
          };
          pins."Junior Training Sheet" = {
            url = "https://docs.google.com/spreadsheets/d/1VV8pN6GlcjrxnYdiuydnj7NhPAXhJLQZEU0svVEVAIQ/edit?gid=875728324#gid=875728324";
            position = 102;
          };
        };
        "Space 2" = {
          position = 2000;
          pins."WhatsApp" = {
            url = "https://web.whatsapp.com/";
            position = 100;
          };
          pins."Email" = {
            url = "https://mail.google.com/mail/u/0/";
            position = 101;
          };
        };
      };

      bookmarks = {
        force = true; # Rewrite bookmarks on each rebuild (overwrite browser changes)
        settings = [
          {
            name = "Bookmarks Toolbar";
            toolbar = true;
            bookmarks = [
              {
                name = "fmhy";
                url = "https://fmhy.net/";
              }
              {
                name = "zlib";
                url = "https://z-lib.gd";
              }
              {
                name = "scihub";
                url = "https://https://sci-hub.sg/";
              }
              {
                name = "awesome lists :D";
                url = "https://awesome.ecosyste.ms/";
              }
              {
                name = "awesome sets";
                url = "https://www.youtube.com/playlist?list=PLnXjR45u52aEF0mDRFG2qi5Xo_jVvtP25";
              }
              {
                name = "tiny desk";
                url = "https://www.youtube.com/playlist?list=PLnXjR45u52aHeDQKuMAmex3QzlBdk7fWk";
              }
              {
                name = "music to listen to";
                url = "https://www.youtube.com/playlist?list=PLeq773rK4YYM";
              }
              {
                name = "watch later!!!";
                url = "https://www.youtube.com/playlist?list=WL";
              }
            ];
          }
        ];
      };
    };
  };
}
