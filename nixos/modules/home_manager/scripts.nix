{ hostName, ... }:
{
  # Append ~/scripts to PATH (https://discourse.nixos.org/t/link-scripts-to-bin-home-manager/41774/2)
  programs.bash.enable = true; # I don't fully understand why this line is needed, given that zsh is enabled.
  home.sessionPath = [
    "$HOME/scripts"
  ];

  home.file =
    let
      sourceDir = ../../../configs/scripts;
      scriptFiles = builtins.readDir sourceDir;
    in
    builtins.listToAttrs (
      map
        (file: {
          name = "scripts/${file}";
          value.source = sourceDir + "/${file}";
          value.executable = true;
        })
        (
          builtins.filter (
            file: scriptFiles.${file} == "regular" && builtins.match "rebuild.*" file == null
          ) (builtins.attrNames scriptFiles)
        )
    )
    // {
      "scripts/rebuild.sh" = {
        source = sourceDir + "/rebuild_${hostName}.sh";
        executable = true;
      };
    };
}
