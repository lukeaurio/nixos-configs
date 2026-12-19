{...}: {
  flake.modules.homeManager.desktop = {
    programs.nixcord = {
      enable = true;
      vesktop.enable = true;
    };
  };
}
