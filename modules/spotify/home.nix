{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  debug-port = "9333";
  colors-file = "${config.xdg.configHome}/spicetify/colors.css";

  accent-hover = "color-mix(in srgb, var(--spice-button-active) 80%, white)";
  accent-press = "color-mix(in srgb, var(--spice-button-active) 80%, black)";
  accent-deep = "color-mix(in srgb, var(--spice-button-active) 55%, black)";

  leftover-greens = {
    "3be477" = accent-hover;
    "60e890" = accent-hover;
    "1abc54" = accent-press;
    "21df65" = accent-press;
    "0d5928" = accent-deep;
    "0e642d" = accent-deep;
    "107434" = accent-deep;
    "127e38" = accent-deep;
    "12833a" = accent-deep;
    "159542" = accent-deep;
    "169f47" = accent-deep;
  };

  spiced-spotify = inputs.spicetify-nix.lib.mkSpicetify pkgs { };

  live-spotify = spiced-spotify.overrideAttrs (old: {
    postInstall = old.postInstall + ''
      sed -i ${
        lib.concatStringsSep " " (
          lib.mapAttrsToList (hex: color: "-e 's/#${hex}\\b/${color}/gI'") leftover-greens
        )
      } $out/share/spotify/Apps/xpui/*.css
      ln -sf ${colors-file} $out/share/spotify/Apps/xpui/colors.css
    '';
    preFixup = (old.preFixup or "") + ''
      gappsWrapperArgs+=(--add-flags "--remote-debugging-port=${debug-port}")
    '';
  });

  spotify-reload-colors = pkgs.writeShellApplication {
    name = "spotify-reload-colors";
    runtimeInputs = with pkgs; [
      coreutils
      curl
      jq
      websocat
    ];
    text = ''
      targets=$(curl -sf --max-time 1 "http://127.0.0.1:${debug-port}/json") || exit 0
      apply='(css => { let s = document.getElementById("matugen-live"); if (!s) { s = document.createElement("style"); s.id = "matugen-live"; } s.textContent = css; const l = [...document.querySelectorAll("link")].find(x => x.getAttribute("href") === "colors.css"); if (l) l.after(s); else document.body.append(s); })'
      message=$(jq -nc --arg fn "$apply" --rawfile css "${colors-file}" '{id: 1, method: "Runtime.evaluate", params: {expression: ($fn + "(" + ($css | tojson) + ")")}}')

      jq -r '.[] | select(.type == "page" and (.url | contains("xpui"))) | .webSocketDebuggerUrl' <<< "$targets" | while read -r ws; do
        timeout 3 websocat -n1 "$ws" <<< "$message" >/dev/null || true
      done
    '';
  };
in
{
  home.packages = [
    live-spotify
    spotify-reload-colors
  ];

  wayland.windowManager.hyprland.settings.window_rule = [
    { match = { class = "spotify"; }; opacity = "0.86 0.79"; }
  ];
}
