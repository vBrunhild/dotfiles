{config, ...}: let
  palette = config.palette.withHashtag;
in
  with palette; {
    dark = {
      mPrimary = primary;
      mOnPrimary = background;
      mSecondary = secondary;
      mOnSecondary = background;
      mTertiary = blue;
      mOnTertiary = background;
      mError = red;
      mOnError = background;
      mSurface = background;
      mOnSurface = white;
      mSurfaceVariant = black;
      mOnSurfaceVariant = foreground;
      mOutline = light-gray;
      mShadow = background;
      mHover = blue;
      mOnHover = background;

      terminal = {
        inherit background foreground;
        cursor = foreground;
        cursorText = background;
        selectionBg = dark-gray;
        selectionFg = white;
        normal = {
          inherit black red green yellow blue cyan white;
          magenta = purple;
        };
        bright = {
          inherit red green yellow blue cyan;
          black = light-gray;
          magenta = purple;
          white = dark-gray;
        };
      };
    };
  }
