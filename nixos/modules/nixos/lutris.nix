{ pkgs, ... }: {
  users.users."filo".packages = with pkgs; [
    (lutris.override {
      extraPkgs = pkgs: [
        # List package dependencies here
      ];
    })
  ];
}
