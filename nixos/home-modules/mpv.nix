{
  pkgs,
  guardRole,
  ...
}:

guardRole "desktop" {
  programs.mpv = {
    enable = true;
    scripts = [
      pkgs.mpvScripts.mpris # Allows media keys (Play/Pause) to work
      pkgs.mpvScripts.modernz # Sleek modern OSC replacing the default UI
      pkgs.mpvScripts.thumbfast # Adds hover-thumbnails to the seekbar
    ];
    config = {
      # High-quality video settings
      profile = "gpu-hq";
      vo = "gpu-next";
      hwdec = "auto-safe";
      gpu-context = "wayland";

      # HDR/DV -> SDR: let source/display metadata drive tone mapping
      tone-mapping = "spline";
      gamut-mapping-mode = "perceptual";
      target-colorspace-hint = "auto";
      hdr-compute-peak = "auto";
      dither-depth = "auto";

      # UI preferences
      border = "no"; # Hide window title bar (UOSC handles this)
      osd-bar = "no"; # Hide the default ugly text bar
    };
  };
}
