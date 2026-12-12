import 'package:flutter/widgets.dart';

/// True when the app language selected by the user is Amharic.
bool isAmharicLocale(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'am';

/// Reads a bilingual catalog field (`<field>_en` / `<field>_am`) for the
/// currently selected language, falling back to the other language.
String localizedField(
  BuildContext context,
  Map<String, dynamic>? record, {
  String field = 'name',
  String fallback = '',
}) {
  if (record == null) return fallback;
  final am = isAmharicLocale(context);
  final preferred = (record[am ? '${field}_am' : '${field}_en'] ?? '')
      .toString()
      .trim();
  if (preferred.isNotEmpty) return preferred;
  final other =
      (record[am ? '${field}_en' : '${field}_am'] ?? '').toString().trim();
  return other.isNotEmpty ? other : fallback;
}
