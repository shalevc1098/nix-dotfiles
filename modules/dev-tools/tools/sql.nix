{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    sqlite
    letos
  ];
}