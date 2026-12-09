{
  guardRole,
  hasRole,
  lib,
  pkgs,
  config,
  ...
}:

let
  theme = import ../lib/theme.nix;
in
guardRole "gnome" {
  home = {
    packages = with pkgs; [
      gcr_4
      gnomeExtensions.simple-taskbar
      # gnomeExtensions.luminus-desktop
      # (gnomeExtensions.vicinae.overrideAttrs (oldAttrs: {
      #   postInstall = (oldAttrs.postInstall or "") + ''
      #     sed -i 's/return JSON.stringify(filteredWindows);/return "[]";/g' $out/share/gnome-shell/extensions/vicinae@dagimg-dot/core/dbus/services/windows-service.js
      #   '';
      # }))
      gnomeExtensions.vicinae
      gnomeExtensions.appindicator
      gnomeExtensions.user-themes
      libayatana-appindicator
    ];

    file = {
      "Templates/Untitled Document".text = "";
      ".local/share/gnome-shell/extensions/vicinae-superkey@local/extension.js".source =
        ./vicinae-superkey/extension.js;
      ".local/share/gnome-shell/extensions/vicinae-superkey@local/metadata.json".source =
        ./vicinae-superkey/metadata.json;
      ".local/share/icons/simple-taskbar/terraria.png".source = ../assets/simple-taskbar/terraria.png;
    };
  };
  xdg.userDirs = {
    enable = true;
    templates = "${config.home.homeDirectory}/Templates";
    createDirectories = true;
  };

  dconf.settings = {
    "org/gnome/shell" = {
      enabled-extensions =
        (with pkgs.gnomeExtensions; [
          simple-taskbar.extensionUuid
          # luminus-desktop.extensionUuid
          vicinae.extensionUuid
          "vicinae-superkey@local"
          appindicator.extensionUuid
          user-themes.extensionUuid
        ])
        ++ lib.optionals (hasRole "local-dev") [ "on-demand-assistant@local" ];
    };

    "org/gnome/shell/extensions/user-theme" = {
      name = theme.gtk.dark.shellTheme;
    };

    "org/gnome/settings-daemon/plugins/power" = {
      lid-close-ac-action = "nothing";
      lid-close-battery-action = "nothing";
    };

    "org/gnome/desktop/peripherals/mouse" = {
      accel-profile = "flat";
    };

    "org/gnome/desktop/peripherals/keyboard" = {
      delay = lib.hm.gvariant.mkUint32 152;

      repeat-interval = lib.hm.gvariant.mkUint32 46;
    };

    "org/gnome/mutter" = {
      experimental-features = [
        "scale-monitor-framebuffer"
        "xwayland-native-scaling"
      ];
    };

    "org/gnome/desktop/default-applications/terminal" = {
      exec = "kitty";
      exec-arg = "-e";
    };

    "org/gnome/desktop/interface" = {
      font-name = theme.fonts.regular;
      document-font-name = theme.fonts.document;
      monospace-font-name = theme.fonts.monospace;
      show-battery-percentage = lib.hm.gvariant.mkBoolean true;
      clock-format = "12h";
      enable-hot-corners = lib.hm.gvariant.mkBoolean false;
      enable-animations = lib.hm.gvariant.mkBoolean false;
      cursor-size = lib.hm.gvariant.mkInt32 theme.cursorSize;
      overlay-scrolling = lib.hm.gvariant.mkBoolean false;
    };

    "org/gtk/settings/file-chooser" = {
      show-hidden = lib.hm.gvariant.mkBoolean true;
    };

    "org/gtk/gtk4/settings/file-chooser" = {
      show-hidden = lib.hm.gvariant.mkBoolean true;
    };

    "org/gnome/desktop/sound" = {
      allow-volume-above-100-percent = lib.hm.gvariant.mkBoolean true;
    };

    "org/gnome/desktop/privacy" = {
      remove-old-temp-files = lib.hm.gvariant.mkBoolean true;
    };

    # Alt+Tab switches between windows (not just apps)
    "org/gnome/desktop/wm/keybindings" = {
      switch-applications = [ ];
      switch-applications-backward = [ ];
      switch-windows = [ "<Alt>Tab" ];
      switch-windows-backward = [ "<Shift><Alt>Tab" ];
    };

    "org/gnome/shell/keybindings" = {
      show-screenshot-ui = [ "<Shift><Super>s" ];
    };

    "org/gnome/settings-daemon/plugins/media-keys" = {
      custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/copyq/"
      ];
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/copyq" = {
      name = "CopyQ";
      command = "copyq toggle";
      binding = "<Control>Ntilde";
    };

    "org/gnome/desktop/wm/preferences" = {
      titlebar-font = theme.fonts.titlebar;
      titlebar-uses-system-font = lib.hm.gvariant.mkBoolean false;
      switch-windows = "current";
    };

    "org/gnome/shell/app-switcher" = {
      current-workspace-only = true;
    };

    # Simple Taskbar: bottom panel showing running apps
    "org/gnome/shell/extensions/simple-taskbar" = {
      active-panel-mode = "taskbar";
      panel-position = "bottom";
      panel-height = 32;
      panel-height-follow-icon-size = true;
      icon-size = 21;
      icon-edge-padding = 3;
      icon-spacing = 14;
      app-alignment = "left";
      combine-app-buttons-mode = "never";
      hide-app-labels = true;
      isolate-workspaces = true;
      application-hover-action = "show-previews";
      launch-to-desktop-enabled = true;
      tray-overflow-enabled = true;
      panel-item-order = [
        "left-box"
        "center-box"
        "right-box"
        "activities"
        "start-button"
        "focused-app"
        "applications"
        "folder-menu"
        "tray-overflow"
        "system-menu"
        "clock"
        "show-desktop"
      ];
      taskbar-full-width-side-padding = 0;
      taskbar-dynamic-floating = false;
      volume-mixer-enabled = false;
      taskbar-highlight-size = 31;
      taskbar-highlight-length = 47;
      panel-dodge-windows-enabled = false;

      # Start button uses the canonical Terraria tree; Super stays on vicinae.
      windows-start-menu-enabled = true;
      start-button-custom-icon = "file://${config.home.homeDirectory}/.local/share/icons/simple-taskbar/terraria.png";
      gnome-start-button-visible = false;
      start-menu-super-key = false;
      start-menu-super-tab = false;
      super-number-keybindings-enabled = false;
      grid-alt-tab-enabled = false;

      show-notification-badges = true;
      show-pinned-app-separator = true;
      taskbar-show-trash = false;
      show-desktop-button-visible = true;
      clock-style = "gnome";

      running-indicator-size = 3;
      custom-indicator-colors-enabled = true;
      focused-indicator-color = "rgb(255,0,173)";

      transparency-enabled = true;
      transparency-on-unmaximized = true;
      transparency-level = 0;
      transparency-dynamic-level = 11;
      transparency-dynamic-behavior = "maximized-windows";
    };

    "org/gnome/shell/extensions/vicinae" = {
      show-status-indicator = lib.hm.gvariant.mkBoolean false;
    };

    "org/gnome/shell/extensions/appindicator" = {
      legacy-tray-enabled = lib.hm.gvariant.mkBoolean true;
      icon-size = lib.hm.gvariant.mkInt32 0; # use theme default
      tray-pos = "right";
      tray-order = lib.hm.gvariant.mkInt32 1;
    };

    # doesn't do anything, need fix.
    "org/gnome/shell/extensions/blur-my-shell/applications" = {
      blur = lib.hm.gvariant.mkBoolean true;
    };

    # Nautilus default sorting: newest modified first
    # "org/gnome/nautilus/preferences" = {
    #   default-sort-order = "mtime";
    #   default-sort-in-reverse-order = lib.hm.gvariant.mkBoolean true;
    # };
  };
}
