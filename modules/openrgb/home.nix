{ hyprLib, ... }:
let
  profileName = "main";
in
{
  xdg.desktopEntries."org.openrgb.OpenRGB" = {
    name = "OpenRGB";
    comment = "Control RGB lighting";
    icon = "org.openrgb.OpenRGB";
    exec = "openrgb --nodetect";
    terminal = false;
    categories = [
      "Utility"
    ];
    settings = {
      StartupWMClass = "openrgb";
    };
  };

  wayland.windowManager.hyprland.settings.on = [
    (hyprLib.mkStartHook [ "openrgb --nodetect -p ${profileName}" ])
  ];
}
