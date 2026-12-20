{ inputs, ... }:
{
  flake.modules.nixos.sable = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.sable-next.packages.${pkgs.stdenv.hostPlatform.system}.sable-desktop
    ];
  };
}
