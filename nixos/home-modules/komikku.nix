{
  pkgs,
  guardRole,
  ...
}:

guardRole "desktop" {
  home.packages = [
    pkgs.komikku
  ];
}
