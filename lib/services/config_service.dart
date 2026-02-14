import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_service.dart';

// ═══════════════════════════════════════════════════════════════
// ⚙️ CONFIG SERVICE - إدارة المحتوى القانوني
// ═══════════════════════════════════════════════════════════════

class ConfigService {
  // Singleton
  static final ConfigService _instance = ConfigService._internal();
  factory ConfigService() => _instance;
  ConfigService._internal();

  // Services
  final FirebaseService _firebase = FirebaseService();

  // ═══════════════════════════════════════════════════════════
  // 📥 FETCH LEGAL CONTENT
  // ═══════════════════════════════════════════════════════════

  /// جلب المحتوى القانوني من Firestore
  /// Returns Map with keys: 'privacy_ar', 'privacy_en', 'terms_ar', 'terms_en'
  Future<Map<String, String>> fetchLegalContent() async {
    try {
      final doc = await _firebase.firestore
          .collection('config')
          .doc('legal')
          .get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        return {
          'privacy_ar': data['privacy_ar'] as String? ?? _getDefaultPrivacyAr(),
          'privacy_en': data['privacy_en'] as String? ?? _getDefaultPrivacyEn(),
          'terms_ar': data['terms_ar'] as String? ?? _getDefaultTermsAr(),
          'terms_en': data['terms_en'] as String? ?? _getDefaultTermsEn(),
        };
      }
    } catch (e) {
      print('❌ Error fetching legal content: $e');
    }

    // Fallback: Return default hardcoded strings
    return _getDefaultLegalContent();
  }

  // ═══════════════════════════════════════════════════════════
  // 💾 UPDATE LEGAL CONTENT (ADMIN)
  // ═══════════════════════════════════════════════════════════

  /// تحديث المحتوى القانوني في Firestore
  /// data should contain: 'privacy_ar', 'privacy_en', 'terms_ar', 'terms_en'
  Future<void> updateLegalContent(Map<String, String> data) async {
    try {
      await _firebase.firestore
          .collection('config')
          .doc('legal')
          .set(data, SetOptions(merge: true));
      
      print('✅ Legal content updated successfully');
    } catch (e) {
      print('❌ Error updating legal content: $e');
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 📄 DEFAULT LEGAL CONTENT (FALLBACK)
  // ═══════════════════════════════════════════════════════════

  /// المحتوى الافتراضي للسياسة الخصوصية بالعربية
  String _getDefaultPrivacyAr() {
    return '''سياسة الخصوصية لتطبيق Smart Words

آخر تحديث: فبراير 2026

مقدمة
نحن في Smart Words نلتزم بحماية خصوصيتك. توثق هذه السياسة كيفية جمعنا واستخدامنا لمعلوماتك.

جمع البيانات
نجمع المعلومات التالية:
- معلومات الحساب (البريد الإلكتروني، الاسم)
- بيانات اللعب (التقدم، النقاط، الإنجازات)
- بيانات الجهاز (لأغراض التحليل)

استخدام البيانات
نستخدم بياناتك لـ:
- تحسين تجربة اللعب
- توفير الدعم الفني
- تحليل الأداء

مشاركة البيانات
لا نشارك بياناتك مع أطراف ثالثة إلا عند الضرورة.

للمزيد من المعلومات، يرجى التواصل معنا عبر: support@smartwords.com''';
  }

  /// المحتوى الافتراضي للسياسة الخصوصية بالإنجليزية
  String _getDefaultPrivacyEn() {
    return '''Privacy Policy for Smart Words

Last Updated: February 2026

Introduction
At Smart Words, we are committed to protecting your privacy. This policy outlines how we collect and use your information.

Data Collection
We collect the following information:
- Account information (email, name)
- Gameplay data (progress, scores, achievements)
- Device information (for analytics)

Data Usage
We use your data to:
- Improve gameplay experience
- Provide technical support
- Analyze performance

Data Sharing
We do not share your data with third parties except when necessary.

For more information, please contact us at: support@smartwords.com''';
  }

  /// المحتوى الافتراضي لشروط الاستخدام بالعربية
  String _getDefaultTermsAr() {
    return '''شروط الاستخدام لتطبيق Smart Words

آخر تحديث: فبراير 2026

قبول الشروط
باستخدامك لهذا التطبيق، فإنك توافق على الالتزام بهذه الشروط.

الاستخدام المسموح
- يُسمح باستخدام التطبيق لأغراض شخصية فقط
- يُمنع الغش أو التلاعب باللعبة

المحتوى
جميع المحتويات محمية بحقوق الملكية الفكرية.

المسؤولية
نحن غير مسؤولين عن أي خسائر ناتجة عن استخدام التطبيق.

للمزيد من المعلومات، يرجى التواصل معنا عبر: support@smartwords.com''';
  }

  /// المحتوى الافتراضي لشروط الاستخدام بالإنجليزية
  String _getDefaultTermsEn() {
    return '''Terms of Service for Smart Words

Last Updated: February 2026

Acceptance of Terms
By using this app, you agree to comply with these terms.

Permitted Use
- Personal use only is permitted
- Cheating or game manipulation is prohibited

Content
All content is protected by intellectual property rights.

Liability
We are not responsible for any losses resulting from app usage.

For more information, please contact us at: support@smartwords.com''';
  }

  /// جميع المحتويات الافتراضية
  Map<String, String> _getDefaultLegalContent() {
    return {
      'privacy_ar': _getDefaultPrivacyAr(),
      'privacy_en': _getDefaultPrivacyEn(),
      'terms_ar': _getDefaultTermsAr(),
      'terms_en': _getDefaultTermsEn(),
    };
  }

  /// Get default legal content (public method for fallback)
  Map<String, String> getDefaultLegalContent() {
    return _getDefaultLegalContent();
  }
}
