import 'package:flutter/widgets.dart';

/// Radius sudut yang dipakai komponen SiWorkout.
abstract final class AppRadius {
  static const double small = 12;
  static const double medium = 16;
  static const double large = 24;
  static const double pill = 999;

  static const BorderRadius smallRadius = BorderRadius.all(
    Radius.circular(small),
  );
  static const BorderRadius mediumRadius = BorderRadius.all(
    Radius.circular(medium),
  );
  static const BorderRadius largeRadius = BorderRadius.all(
    Radius.circular(large),
  );
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}
