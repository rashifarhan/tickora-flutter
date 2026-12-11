import 'package:flutter/widgets.dart';

/// Corner radii: pills for controls and badges, soft cards, rounded inputs.
abstract final class AppRadii {
  static const double pillValue = 999;
  static const double cardValue = 20;
  static const double inputValue = 12;

  static const BorderRadius pill = BorderRadius.all(Radius.circular(pillValue));
  static const BorderRadius card = BorderRadius.all(Radius.circular(cardValue));
  static const BorderRadius input = BorderRadius.all(
    Radius.circular(inputValue),
  );
}
