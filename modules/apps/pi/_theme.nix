{config, ...}: let
  inherit (config.palette.lib) mix;
  colors = config.palette.withHashtag;
  tint = amount: color: mix amount color colors.background;
in
  with colors; {
    "$schema" = "https://pi.dev/schemas/theme.schema.json";
    name = "palette";
    appearance = "dark";
    vars = {
      text = white;
      muted = mix 0.6 white light-gray;
      dim = mix 0.4 white light-gray;
    };
    colors = {
      accent = primary;
      border = blue;
      borderAccent = primary;
      borderMuted = light-gray;
      success = green;
      error = red;
      warning = yellow;
      muted = "muted";
      dim = "dim";
      text = "text";
      thinkingText = "muted";
      selectedBg = dark-gray;
      scrollbarTrack = dark-gray;
      scrollbarThumb = light-gray;
      searchMatchBg = tint 0.25 yellow;
      searchMatchText = "text";
      userMessageBg = black;
      userMessageText = "text";
      customMessageBg = tint 0.15 purple;
      customMessageText = "muted";
      customMessageLabel = purple;
      toolPendingBg = black;
      toolSuccessBg = tint 0.15 green;
      toolErrorBg = tint 0.15 red;
      toolTitle = "text";
      toolOutput = "muted";

      mdHeading = yellow;
      mdLink = blue;
      mdLinkUrl = "muted";
      mdCode = purple;
      mdCodeBlock = green;
      mdCodeBlockBorder = "dim";
      mdQuote = "muted";
      mdQuoteBorder = "dim";
      mdHr = "dim";
      mdListBullet = primary;

      toolDiffAdded = green;
      toolDiffRemoved = red;
      toolDiffContext = "muted";

      syntaxComment = "dim";
      syntaxKeyword = purple;
      syntaxFunction = blue;
      syntaxVariable = red;
      syntaxString = green;
      syntaxNumber = orange;
      syntaxType = yellow;
      syntaxOperator = cyan;
      syntaxPunctuation = "muted";

      thinkingOff = "dim";
      thinkingMinimal = mix 0.5 blue light-gray;
      thinkingLow = blue;
      thinkingMedium = cyan;
      thinkingHigh = purple;
      thinkingXhigh = red;
      thinkingMax = orange;
      bashMode = orange;
    };
    export = {
      pageBg = background;
      cardBg = black;
      infoBg = tint 0.25 yellow;
    };
  }
