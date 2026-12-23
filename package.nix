# T3 Code desktop app, from upstream's stable AppImage release.
# The pinned release lives in source.json; refresh it with ./update.
{
  lib,
  appimageTools,
  buildFHSEnv,
  cloudflared,
  fetchurl,
  makeDesktopItem,
  runtimeShell,
  writeShellScript,
  writeText,
}:

let
  source = lib.importJSON ./source.json;
  inherit (source) version;

  image = appimageTools.extract {
    pname = "t3-code";
    inherit version;
    src = fetchurl { inherit (source) url hash; };
  };

  policy = writeText "t3-code-policy.json" (builtins.toJSON {
    schemaVersion = 1;
    organization = "t3code-nix (unofficial package)";
    limits = {
      telemetry = false;
      # Nix owns updates; the in-app updater cannot replace a store path.
      updates.mode = "off";
    };
  });

  desktopItem = makeDesktopItem {
    name = "t3-code";
    desktopName = "T3 Code";
    exec = "t3-code";
    icon = "t3-code";
    categories = [ "Development" ];
  };
in
buildFHSEnv (appimageTools.defaultFhsEnvArgs // {
  pname = "t3-code";
  inherit version;
  extraBwrapArgs = [
    "--ro-bind ${policy} /etc/t3code/policy.json"
  ];
  runScript = writeShellScript "t3-code-launch" ''
    export T3CODE_TELEMETRY_ENABLED=false DO_NOT_TRACK=1
    export T3CODE_OTEL_SDK_DISABLED=true OTEL_SDK_DISABLED=true
    # T3 Connect's relay tunnel: use nixpkgs' cloudflared instead of letting
    # T3 download its own copy from GitHub into ~/.t3/tools.
    export T3CODE_CLOUDFLARED_PATH=${lib.getExe cloudflared}
    export APPDIR=${image}
    if [ -n "''${T3CODE_FHS_CLI-}" ]; then
      # bin/t3: the bundled CLI, run inside this FHS env and policy.
      unset T3CODE_FHS_CLI
      export ELECTRON_RUN_AS_NODE=1
      exec ${image}/t3code ${image}/resources/app.asar/apps/server/dist/bin.mjs "$@"
    fi
    exec ${image}/AppRun "$@"
  '';
  # The launcher the app writes to ~/.t3/bin/t3 runs Electron outside the FHS
  # env, which fails on NixOS. The modules link this one there instead; the
  # app leaves launchers it did not write alone.
  extraInstallCommands = ''
    cat > "$out/bin/t3" <<'EOF'
    #!${runtimeShell}
    export T3CODE_HOME="''${T3CODE_HOME:-$HOME/.t3}"
    export T3CODE_CLI_PATH="''${T3CODE_CLI_PATH:-$HOME/.t3/bin/t3}"
    T3CODE_FHS_CLI=1 exec @out@/bin/t3-code "$@"
    EOF
    substituteInPlace "$out/bin/t3" --replace-fail @out@ "$out"
    chmod +x "$out/bin/t3"
    mkdir -p "$out/share/applications" "$out/share/icons/hicolor/512x512/apps"
    ln -s ${desktopItem}/share/applications/t3-code.desktop "$out/share/applications/"
    ln -s ${image}/.DirIcon "$out/share/icons/hicolor/512x512/apps/t3-code.png"
  '';

  meta = {
    description = "Desktop GUI for coding agents";
    homepage = "https://github.com/pingdotgg/t3code";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "t3-code";
  };
})
