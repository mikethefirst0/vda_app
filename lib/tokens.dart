part of 'main.dart';

/// Design tokens: one source for spacing, radii and motion.
/// Use these instead of ad-hoc numbers in new and touched code.
abstract final class Space {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Minimum touch target (Material / WCAG).
  static const double touch = 48;
}

abstract final class Radii {
  static const double chip = 8;
  static const double card = 16;
  static const double sheet = 28;

  static const BorderRadius chipR = BorderRadius.all(Radius.circular(chip));
  static const BorderRadius cardR = BorderRadius.all(Radius.circular(card));
  static const BorderRadius sheetR = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}

abstract final class Motion {
  static const Duration tap = Duration(milliseconds: 200);
  static const Duration state = Duration(milliseconds: 300);
  static const Duration screen = Duration(milliseconds: 500);
  static const Curve enter = Curves.easeOutCubic;
  static const Curve standard = Curves.easeInOutCubic;

  /// Honours the in-app "motion" switch.
  static Duration of(Duration d) => motion ? d : Duration.zero;
}
