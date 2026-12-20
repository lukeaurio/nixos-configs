{ inputs, ... }:
{
  flake.modules.homeManager.chat =
    { config, lib, pkgs, ... }:
    let
      inherit (config.lib.stylix.colors.withHashtag)
        base00
        base01
        base04
        base05
        base08
        base09
        base0B
        base0D
        ;
      channel = color: offset: lib.fromHexString (builtins.substring offset 2 color);
      # Emit hex shades so the theme creator can edit them in its colour pickers.
      mix =
        from: to: percent:
        "#"
        +
          lib.concatMapStrings
            (
              offset:
              let
                value = (channel from offset * (100 - percent) + channel to offset * percent + 50) / 100;
              in
              lib.fixedWidthString 2 "0" (lib.toLower (lib.toHexString value))
            )
            [
              1
              3
              5
            ];
      brightness = color: 2126 * channel color 1 + 7152 * channel color 3 + 722 * channel color 5;
      kind =
        if config.stylix.polarity != "either" then
          config.stylix.polarity
        else if brightness base00 < brightness base05 then
          "dark"
        else
          "light";

      shades = name: color: toward: hover: active: line: {
        ${name} = color;
        "${name}-hover" = mix color toward hover;
        "${name}-active" = mix color toward active;
        "${name}-line" = mix color toward line;
      };
      surfaces =
        lib.concatMapAttrs
          (
            name: color: shades "${name}-container" color base05 5 10 16 // { "${name}-on-container" = base05; }
          )
          {
            bg = base00;
            surface = base01;
            surface-var = mix base00 base01 45;
          };
      accents =
        lib.concatMapAttrs
          (
            name: color:
            shades "${name}-main" color base05 8 16 24
            // shades "${name}-container" (mix base00 color 20) color 8 15 23
            // {
              "${name}-on-main" = base00;
              "${name}-on-container" = base05;
            }
          )
          {
            primary = base0D;
            sec = base04;
            success = base0B;
            warn = base09;
            crit = base08;
          };
      tokens =
        surfaces
        // accents
        // {
          focus-ring = base0D + (if kind == "dark" then "80" else "66");
          overlay = if kind == "dark" then "${base00}d9" else "#00000066";
          shadow = if kind == "dark" then "#00000066" else "#0000001a";
          radius = "8px";
        };
    in
    {
      home.packages = [
        inputs.sable-next.packages.${pkgs.stdenv.hostPlatform.system}.sable-desktop
      ];

      programs.nixcord = {
        enable = true;
        vesktop.enable = true;
      };

      xdg.configFile = lib.mkIf (config.stylix.enable or false) {
        "sable/stylix.sable.css".text = ''
          /*
          @sable-theme
          id: stylix
          name: Stylix
          kind: ${kind}
          contrast: low
          */

          body.sable-remote-theme {
            ${lib.concatStringsSep "\n  " (
              lib.mapAttrsToList (name: value: "--sable-${name}: ${value};") tokens
            )}
          }
        '';
      };
    };
}
