{config, ...}: let
  inherit (config.palette.lib) mix;
  colors = config.palette.withHashtag;
  shimmer = color: mix 0.3 colors.white color;
  tint = amount: color: mix amount color colors.background;
in
  with colors; {
    name = "Palette";
    base = "dark";
    overrides = {
      claude = primary;
      claudeShimmer = shimmer primary;
      text = white;
      inverseText = background;
      inactive = mix 0.5 white light-gray;
      inactiveShimmer = shimmer (mix 0.5 white light-gray);
      subtle = light-gray;
      suggestion = blue;
      permission = blue;
      permissionShimmer = shimmer blue;
      remember = cyan;

      success = green;
      error = red;
      warning = yellow;
      warningShimmer = shimmer yellow;
      merged = purple;

      promptBorder = light-gray;
      promptBorderShimmer = shimmer light-gray;
      planMode = cyan;
      autoAccept = purple;
      bashBorder = orange;
      ide = blue;
      fastMode = orange;
      fastModeShimmer = shimmer orange;

      diffAdded = tint 0.25 green;
      diffRemoved = tint 0.25 red;
      diffAddedDimmed = tint 0.12 green;
      diffRemovedDimmed = tint 0.12 red;
      diffAddedWord = tint 0.45 green;
      diffRemovedWord = tint 0.45 red;

      userMessageBackground = black;
      userMessageBackgroundHover = tint 0.5 dark-gray;
      bashMessageBackgroundColor = black;
      memoryBackgroundColor = black;
      selectionBg = dark-gray;

      rate_limit_fill = primary;
      rate_limit_empty = dark-gray;

      red_FOR_SUBAGENTS_ONLY = red;
      blue_FOR_SUBAGENTS_ONLY = blue;
      green_FOR_SUBAGENTS_ONLY = green;
      yellow_FOR_SUBAGENTS_ONLY = yellow;
      purple_FOR_SUBAGENTS_ONLY = purple;
      orange_FOR_SUBAGENTS_ONLY = orange;
      pink_FOR_SUBAGENTS_ONLY = mix 0.5 red purple;
      cyan_FOR_SUBAGENTS_ONLY = cyan;
    };
  }
