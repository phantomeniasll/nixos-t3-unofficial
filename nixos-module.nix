# Plain NixOS, without Home Manager: install T3 Code for every user and make
# `t3` work from a normal terminal.
self:
{ pkgs, ... }:

{
  environment.systemPackages = [
    self.packages.${pkgs.stdenv.hostPlatform.system}.t3-code
  ];

  # The app writes a launcher here that runs Electron outside its FHS env,
  # which fails in a normal NixOS terminal. Replace it at login with a link to
  # the packaged CLI; the app leaves launchers it did not write alone.
  systemd.user.tmpfiles.rules = [
    "L+ %h/.t3/bin/t3 - - - - /run/current-system/sw/bin/t3"
  ];
}
