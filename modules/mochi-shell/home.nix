{
  hyprLib,
  inputs,
  ...
}:
{
  imports = [
    inputs.mochi-shell.homeManagerModules.default
  ];

  # settings stay in ~/.config/mochi-shell/config.json, editable from mochi's Settings window
  # (anything set here would be locked there)
  programs.mochi-shell = {
    enable = true;
  };

  # mochi sets its own blur / no_anim layer rules at runtime
  wayland.windowManager.hyprland.settings = {
    on = [
      (hyprLib.mkStartHook [ "mochi" ])
    ];

    bind = [
      # keyd turns a SUPER tap into SUPER + Space; holding SUPER stays a modifier
      (hyprLib.mkBindExec "SUPER + Space" "mochi ipc call launcher toggle || (pgrep wofi && pkill wofi || wofi)")
      (hyprLib.mkBindExec "CTRL + SUPER + R" "mochi kill; sleep 0.2 && mochi -n")
      (hyprLib.mkBindExec "SUPER + N" "mochi ipc call panel toggle control")
      (hyprLib.mkBindExec "SUPER + Escape" "mochi ipc call session toggle")
      (hyprLib.mkBindExec "SUPER + Tab" "mochi ipc call overview toggle")
      (hyprLib.mkBindExec "SUPER + W" "mochi ipc call wallpaper toggle")
      (hyprLib.mkBindExec "SUPER + slash" "mochi ipc call keybinds toggle")
      (hyprLib.mkBindExec "ALT + Tab" "mochi ipc call switcher next")
      (hyprLib.mkBindExec "ALT + SHIFT + Tab" "mochi ipc call switcher prev")
    ];
  };
}
