# Home Manager: install T3 Code and make `t3` work from a normal terminal.
self:
{ pkgs, lib, ... }:

let
  t3-code = self.packages.${pkgs.stdenv.hostPlatform.system}.t3-code;
in
{
  home.packages = [ t3-code ];

  # The app writes a launcher here that runs Electron outside its FHS env,
  # which fails in a normal NixOS terminal. Own the path with the packaged
  # CLI; the app leaves launchers it did not write alone. ~/.local/bin/t3
  # (made by the app) already links here.
  home.file.".t3/bin/t3" = {
    source = lib.getExe' t3-code "t3";
    force = true;
  };
}
