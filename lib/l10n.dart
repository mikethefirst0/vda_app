part of 'main.dart';

/// UI language preference (`_locale`): 'ru', 'en' or absent = follow system.
/// Anything else falls back to the system language, then to Russian.
Locale resolveAppLocale(String? pref, Iterable<Locale> system) {
  if (pref == 'ru' || pref == 'en') {
    return Locale(pref!);
  }
  for (final l in system) {
    if (l.languageCode == 'en') {
      return const Locale('en');
    }
    if (l.languageCode == 'ru') {
      return const Locale('ru');
    }
  }
  return const Locale('ru');
}

/// The locale the app is currently showing: manual override in settings,
/// otherwise the first supported system language, otherwise Russian.
Locale effectiveLocale() {
  final pref = v.get('_locale');
  List<Locale> system = const [];
  try {
    final p = WidgetsBinding.instance.platformDispatcher;
    system = p.locales.isEmpty ? [p.locale] : p.locales;
  } catch (_) {
    /* No binding (pure unit tests): Russian. */
  }
  return resolveAppLocale(pref is String ? pref : null, system);
}

/// Localized strings for the current UI language. A getter (not a cached
/// value) so widgets rebuilt after a language change always see the new text.
AppLocalizations get L => lookupAppLocalizations(effectiveLocale());

/// Display name of a palette; stored values (`_palette`) stay unchanged.
String paletteLabel(String name) => switch (name) {
  'Вишня' => L.paletteCherry,
  'Лес' => L.paletteForest,
  'Лаванда' => L.paletteLavender,
  'Море' => L.paletteSea,
  'Терракота' => L.paletteTerracotta,
  _ => name,
};
