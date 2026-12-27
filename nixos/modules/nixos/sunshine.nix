# From https://nixos.wiki/wiki/Sunshine
{
  config,
  pkgs,
  lib,
  ...
}:
{
  services.sunshine = {
    enable = true;
    autoStart = true;
    openFirewall = true;
  };

  # https://github.com/moonlight-stream/moonlight-docs/wiki/Troubleshooting
  #  services.sunshine.package = pkgs.sunshine.override {
  #    cudaSupport = true;
  #    cudaPackages = pkgs.cudaPackages;
  #  };

  security.wrappers.sunshine = {
    owner = "root";
    group = "root";
    capabilities = "cap_sys_admin+p";
    source = "${pkgs.sunshine}/bin/sunshine";
  };

  users.users."filo" = {
    extraGroups = [ "uinput" ];
  };

  # From https://www.reddit.com/r/linux_gaming/comments/17dd245/is_there_a_way_to_have_sunshine_launchbe/
  services.displayManager = {
    autoLogin.enable = true;
    autoLogin.user = "filo";
  };

  # From ChatGPT (https://chatgpt.com/c/6b3098fb-db8c-83ee-94da-7400a230fdb7)
  systemd.user.services.sunshine = {
    wantedBy = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];

    serviceConfig.ExecStartPost = [
      "${pkgs.systemd}/bin/busctl --user call org.cinnamon.ScreenSaver /org/cinnamon/ScreenSaver org.cinnamon.ScreenSaver Lock s ''"
    ];
  };

  # From https://wiki.nixos.org/wiki/Wake_on_LAN
  networking = {
    interfaces = {
      enp4s0 = {
        wakeOnLan.enable = true;
        wakeOnLan.policy = [
          "magic"
        ];
      };
    };
    firewall = {
      allowedUDPPorts = [
        7
        9
      ];
    };
  };
}
