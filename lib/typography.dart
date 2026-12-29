part of 'main.dart';

/// One type scale for the whole app. Only two weights (400 and 600); headings
/// are slightly tightened. Sizes not listed here keep the Material defaults.
/// Reader pages use their own `typeSize` / `leading` settings.
const TextTheme appTextTheme = TextTheme(
  displaySmall: TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    height: 1.2,
  ),
  headlineMedium: TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    height: 1.25,
  ),
  headlineSmall: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    height: 1.27,
  ),
  titleLarge: TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.3,
  ),
  titleMedium: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.4,
  ),
  titleSmall: TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.4,
  ),
  bodyLarge: TextStyle(letterSpacing: 0.15, height: 1.45),
  bodyMedium: TextStyle(letterSpacing: 0.1, height: 1.45),
);
