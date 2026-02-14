import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

/// Extension لتسهيل الوصول إلى الترجمات
extension LocalizationExtension on BuildContext {
  /// الحصول على instance من AppLocalizations
  AppLocalizations get l10n => AppLocalizations.of(this)!;
  
  /// فحص إذا كانت اللغة الحالية عربية
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
}
