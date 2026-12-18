{...}: {
  flake.modules.homeManager.desktop = {
    programs.nixcord = {
      enable = true;
      discord = {
        electron = {
          enable = true;
        };
        vencord = {
          enable = true;
        };
        equicord.enable = false;
      };
    };
  };
}
