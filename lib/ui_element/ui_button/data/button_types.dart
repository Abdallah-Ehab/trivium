enum ButtonType { normal, fast, long, instant }

late final ButtonType buttonType;

Duration get activeDuration {
  switch (buttonType) {
    case ButtonType.fast:
      return Duration(milliseconds: 25);
    case ButtonType.long:
      return Duration(seconds: 1);
    case ButtonType.instant:
      return Duration.zero;
    case ButtonType.normal:
      return Duration(milliseconds: 200);
  }
}

Duration get cooldown {
  switch (buttonType) {
    case ButtonType.fast:
      return Duration(milliseconds: 150);
    case ButtonType.long:
      return Duration(seconds: 2);
    case ButtonType.instant:
      return Duration(milliseconds: 50);
    case ButtonType.normal:
      return Duration(milliseconds: 300);
  }
}

