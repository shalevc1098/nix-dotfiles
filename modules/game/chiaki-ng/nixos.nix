{ ... }:
{
  networking.firewall.allowedUDPPortRanges = [
    {
      from = 9303;
      to = 9319;
    }
  ];
}
