{ pkgs, guardRole, ... }:

guardRole "thinkpadE14" {
  services.ratbagd.enable = true;
  environment.systemPackages = [ pkgs.piper ];
}
