// lib/l10n/l10n_extension.dart
import 'package:flutter/material.dart';
import 'app_localizations.dart';

/// Extension for easy access to localization
extension L10nExtension on BuildContext {
  /// Get AppLocalizations instance
  AppLocalizations get l10n => AppLocalizations.of(this)!;
  
  /// Check if current locale is Arabic
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
  
  /// Get translated text based on locale
  String tr(String ar, String en) => isArabic ? ar : en;
}
