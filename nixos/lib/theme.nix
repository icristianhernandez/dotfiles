let
  cursorSize = 32;
  cursorName = "phinger-cursors-light";
  fontName = "Inter";
  monospaceFontName = "JetBrainsMono Nerd Font";
  fontSize = 11;
in
{
  inherit cursorSize cursorName;

  fonts = {
    regular = "${fontName} ${builtins.toJSON fontSize}";
    document = "${fontName} ${builtins.toJSON fontSize}";
    monospace = "${monospaceFontName} ${builtins.toJSON (fontSize + 1.5)}";
    titlebar = "${fontName} Bold ${builtins.toJSON (fontSize + 1)}";
  };

  packages = {
    cursorTheme = "phinger-cursors";
  };

  gtk = {
    dark = {
      colorScheme = "prefer-dark";
      theme = "Yaru-prussiangreen-dark";
      # shellTheme = "Yaru-prussiangreen-dark";
      shellTheme = "Default";
      accentColor = "teal";
      iconTheme = "Yaru-prussiangreen-dark";
      cursorTheme = "phinger-cursors-light";
    };

    light = {
      colorScheme = "default";
      theme = "Yaru-prussiangreen";
      # shellTheme = "Yaru-prussiangreen";
      shellTheme = "Default";
      accentColor = "teal";
      iconTheme = "Yaru-prussiangreen";
      cursorTheme = "phinger-cursors-dark";
    };
  };
}
