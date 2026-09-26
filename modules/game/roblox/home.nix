{
  pkgs,
  ...
}:
let
  robloxDir = "$HOME/.local/share/bottles/bottles/Roblox-Studio/drive_c/users/steamuser/AppData/Local/Roblox";

  # Official proxy shipped inside Studio. Talks MCP on stdio and hosts
  # ws://127.0.0.1:13469, which Studio connects out to — so this runs in its own
  # prefix rather than the bottle's, which GE-Proton's wine cannot do outside Bottles.
  studio-mcp = pkgs.writeShellScriptBin "studio-mcp" ''
    exe=$(${pkgs.coreutils}/bin/ls -t ${robloxDir}/Versions/*/StudioMCP.exe 2>/dev/null | ${pkgs.coreutils}/bin/head -1)
    if [ -z "$exe" ]; then
      echo "StudioMCP.exe not found — launch Roblox Studio once to install it" >&2
      exit 1
    fi
    export WINEPREFIX="$HOME/.local/share/wineprefixes/studiomcp"
    export WINEDEBUG=-all
    exec ${pkgs.wineWow64Packages.stagingFull}/bin/wine "$exe" --stdio
  '';

  # Holds the WS host open so Studio can connect. The proxy exits if stdin
  # closes, hence the silent pipe. Used as the bottle's pre-run script, so
  # launching Studio from the Bottles GUI starts it too.
  studio-mcp-host = pkgs.writeShellScriptBin "studio-mcp-host" ''
    if ${pkgs.iproute2}/bin/ss -tln | ${pkgs.gnugrep}/bin/grep -q '127.0.0.1:13469'; then
      exit 0
    fi
    ${pkgs.util-linux}/bin/setsid ${pkgs.bash}/bin/bash -c \
      '${pkgs.coreutils}/bin/sleep infinity | ${studio-mcp}/bin/studio-mcp' \
      > /dev/null 2>&1 &
    exit 0
  '';

  roblox-studio = pkgs.writeShellScriptBin "roblox-studio" ''
    ${studio-mcp-host}/bin/studio-mcp-host
    exe=$(${pkgs.coreutils}/bin/ls -t ${robloxDir}/Versions/*/RobloxStudioBeta.exe 2>/dev/null | ${pkgs.coreutils}/bin/head -1)
    if [ -z "$exe" ]; then
      echo "RobloxStudioBeta.exe not found in the Roblox Studio bottle" >&2
      exit 1
    fi
    exec bottles-cli run -b "Roblox Studio" -e "$exe" "$@"
  '';
in
{
  services.flatpak.packages = [
    "org.vinegarhq.Sober"
    "org.vinegarhq.Vinegar"
  ];

  home.packages = [
    studio-mcp
    studio-mcp-host
    roblox-studio
  ];

  wayland.windowManager.hyprland.settings.window_rule = [
    # { match = { class = "steam_proton"; title = "Roblox Studio$"; }; float = true; size = [ "(monitor_w*0.6)" "(monitor_h*0.65)" ]; center = true; }
  ];
}
