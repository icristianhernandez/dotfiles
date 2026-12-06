{
  pkgs,
  inputs,
  guardRole,
  ...
}:

guardRole "local-dev" {
  environment.systemPackages = [
    inputs.on-demand-assistant.packages.${pkgs.stdenv.hostPlatform.system}.on-demand-assistant
    inputs.on-demand-assistant.packages.${pkgs.stdenv.hostPlatform.system}.gnome-extension
  ];
}
