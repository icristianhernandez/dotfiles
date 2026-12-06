{
  inputs,
  pkgs,
  guardRole,
  ...
}:

guardRole "disable-for-now" {
  home.packages = [
    inputs.freesmlauncher.packages.${pkgs.stdenv.hostPlatform.system}.freesmlauncher
  ];
}
