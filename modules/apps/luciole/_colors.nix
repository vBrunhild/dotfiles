{config, ...}: let
  palette = config.palette.withHashtag;
in
  with palette; {
    dark = {
      inherit primary secondary;
      on_primary = background;
      primary_container = dark-gray;
      on_primary_container = primary;
      on_secondary = background;
      secondary_container = dark-gray;
      on_secondary_container = secondary;
      tertiary = blue;
      on_tertiary = background;
      tertiary_container = dark-gray;
      on_tertiary_container = blue;
      error = red;
      on_error = background;
      error_container = dark-gray;
      on_error_container = red;
      surface = background;
      on_surface = white;
      on_surface_variant = foreground;
      surface_container_low = background;
      surface_container = black;
      surface_container_high = black;
      surface_container_highest = dark-gray;
      outline_variant = light-gray;
      shadow = background;
      scrim = "#000000";
      hover = blue;
      on_hover = background;
    };
  }
