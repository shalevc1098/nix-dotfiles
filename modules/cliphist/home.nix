{
  hyprLib,
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    cliphist
    wl-clipboard
  ];

  wayland.windowManager.hyprland.settings = {
    on = [
      (hyprLib.mkStartHook [
        "wl-paste --type text --watch cliphist store"
        "wl-paste --type image --watch cliphist store"
      ])
    ];

    bind = [
      (hyprLib.mkBindExec "SUPER + V" "mochi ipc call launcher clipboard && exit || noctalia msg panel-toggle clipboard && exit || pgrep wofi && pkill wofi || cliphist list | wofi --show dmenu --prompt 'Clipboard' | cliphist decode | wl-copy")
    ];
  };

  services.wl-clip-persist.enable = true;
}
