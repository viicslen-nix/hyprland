{
  osConfig,
  pkgs,
  lib,
  wlLib,
  hlLib,
  ...
}: let
  inherit (wlLib) mkMenu;
  inherit (hlLib) bind exec;

  grim = lib.getExe pkgs.grim;
  hyprctl = lib.getExe' osConfig.programs.hyprland.package "hyprctl";
  jq = lib.getExe pkgs.jq;
  envCmd = lib.getExe' pkgs.coreutils "env";
  sleep = lib.getExe' pkgs.coreutils "sleep";
  wlCopy = lib.getExe' pkgs.wl-clipboard "wl-copy";
  screenshotFile = "$HOME/Pictures/Screenshots/screenshot-$(date +%Y%m%d-%H%M%S).png";
  focusedOutput = ''OUT=$(${hyprctl} -j monitors | ${jq} -r '.[] | select(.focused) | .name')'';

  mkShotScript = name: body:
    lib.getExe (pkgs.writeShellScriptBin name ''
      set -euo pipefail
      ${body}
    '');

  scopes = [
    {
      key = "a";
      desc = "All monitors";
      delay = true;
      setup = "";
      grimArgs = "";
    }
    {
      key = "m";
      desc = "Focused monitor";
      delay = true;
      setup = focusedOutput;
      grimArgs = ''-o "$OUT"'';
    }
    {
      key = "w";
      desc = "Active window";
      delay = true;
      setup = ''GEOM=$(${hyprctl} -j activewindow | ${jq} -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')'';
      grimArgs = ''-g "$GEOM"'';
    }
    {
      key = "r";
      desc = "Region";
      delay = false;
      setup = "GEOM=$(${lib.getExe pkgs.slurp})";
      grimArgs = ''-g "$GEOM"'';
    }
  ];
  scope = lib.listToAttrs (map (s: lib.nameValuePair s.key s) scopes);

  # Sleep after setup, so a region is picked before the wait, not after it.
  saveShotAfter = secs: s:
    mkShotScript "hypr-shot-save-${s.key}-${toString secs}s" ''
      ${s.setup}
      ${sleep} ${toString secs}
      FILE=${screenshotFile}
      mkdir -p "$(dirname "$FILE")"
      ${grim} ${s.grimArgs} "$FILE"
      ${wlCopy} < "$FILE"
    '';
  saveShot = saveShotAfter 0;

  clipShot = s:
    mkShotScript "hypr-shot-clip-${s.key}" ''
      ${s.setup}
      ${grim} ${s.grimArgs} - | ${wlCopy}
    '';

  # Keep the popup-closing delay here, not in the scripts: the direct binds reuse them.
  scopeEntries = shot:
    map (s: {
      inherit (s) key desc;
      cmd = lib.optionalString s.delay "${sleep} 0.8 && " + shot s;
    })
    scopes;
  scopeMenu = shot: mkMenu (scopeEntries shot);

  delayMenu = mkMenu (map (d: {
      inherit (d) key;
      desc = "${toString d.secs} seconds";
      cmd = mkMenu (scopeEntries (saveShotAfter d.secs)
        ++ [
          {
            key = "f";
            desc = "Open with Flameshot";
            cmd = flameshotGuiAfter d.secs;
          }
        ]);
    }) [
      {
        key = "3";
        secs = 3;
      }
      {
        key = "5";
        secs = 5;
      }
      {
        key = "0";
        secs = 10;
      }
    ]);

  # DISPLAY must be cleared, or flameshot captures through XWayland.
  flameshotGuiAfter = secs:
    mkShotScript "hypr-shot-flameshot-${toString secs}s" ''
      ${sleep} ${toString secs}
      exec ${envCmd} DISPLAY= QT_QPA_PLATFORM=wayland ${lib.getExe pkgs.flameshot} gui
    '';
  flameshotGui = flameshotGuiAfter "0.2";

  sattyEdit = mkShotScript "hypr-shot-satty" ''
    FILE=${screenshotFile}
    mkdir -p "$(dirname "$FILE")"
    ${focusedOutput}
    ${grim} -o "$OUT" - \
      | ${lib.getExe pkgs.satty} --filename - \
          --fullscreen \
          --initial-tool crop \
          --copy-command ${wlCopy} \
          --output-filename "$FILE"
  '';
in {
  wayland.windowManager.hyprland.settings.bind = [
    (bind "SUPER + SHIFT + S" (exec (mkMenu [
      {
        key = "s";
        desc = "Save and copy to clipboard";
        cmd = scopeMenu saveShot;
      }
      {
        key = "c";
        desc = "Clipboard only";
        cmd = scopeMenu clipShot;
      }
      {
        key = "d";
        desc = "Delay";
        cmd = delayMenu;
      }
      {
        key = "f";
        desc = "Open with Flameshot";
        cmd = flameshotGui;
      }
      {
        key = "e";
        desc = "Capture and crop with Satty";
        cmd = sattyEdit;
      }
    ])) {})
    (bind "SUPER + CTRL + S" (exec (saveShot scope.w)) {})
    (bind "SUPER + CTRL + SHIFT + S" (exec (saveShot scope.m)) {})
  ];
}
