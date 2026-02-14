# Smart Words - Cloud Functions

## الوظائف المتاحة

### 1. 🔔 إرسال الإشعارات (`sendAdminNotification`)
- **الوصف**: يرسل الإشعارات تلقائياً عند إنشاء إشعار جديد من لوحة التحكم
- **المشغل**: عند إضافة document جديد في `admin_notifications`
- **الإجراء**: 
  - إذا كان `target_user_ids` موجود: يرسل لمستخدمين محددين
  - إذا كان فارغ: يرسل لجميع المستخدمين عبر topic `all_users`

### 2. 👤 تحديث FCM Token (`updateUserFcmToken`)
- **الوصف**: يحدث FCM token للمستخدم ويشترك في topic `all_users`
- **النوع**: Callable function
- **الاستخدام**: من التطبيق عند تسجيل الدخول

### 3. 👋 ترحيب مستخدم جديد (`welcomeNewUser`)
- **الوصف**: يرسل إشعار ترحيب للمستخدمين الجدد
- **المشغل**: عند إنشاء user جديد في `users`

### 4. 🧩 إشعار ألغاز جديدة (`notifyNewPuzzles`)
- **الوصف**: يرسل إشعار يومي إذا تمت إضافة ألغاز جديدة
- **الجدولة**: يومياً الساعة 9:00 صباحاً (توقيت الرياض)

### 5. 🎯 تذكير التحدي اليومي (`dailyChallengeReminder`)
- **الوصف**: تذكير يومي بالتحدي اليومي
- **الجدولة**: يومياً الساعة 10:00 صباحاً (توقيت الرياض)

### 6. 🏷️ إشعار عرض جديد (`notifyNewOffer`)
- **الوصف**: يرسل إشعار عند إنشاء عرض جديد في المتجر
- **المشغل**: عند إضافة عرض جديد في `shop_offers`

### 7. 🧹 تنظيف السجلات (`cleanupAuditLogs`)
- **الوصف**: يحذف سجلات التدقيق الأقدم من 90 يوم
- **الجدولة**: أسبوعياً يوم الأحد الساعة 3:00 صباحاً

---

## طريقة التثبيت والنشر

### المتطلبات
- Node.js 18+
- Firebase CLI (`npm install -g firebase-tools`)
- مشروع Firebase مع Blaze Plan (للـ Cloud Functions)

### خطوات التثبيت

```bash
# 1. انتقل لمجلد functions
cd functions

# 2. ثبت المكتبات
npm install

# 3. سجل الدخول لـ Firebase
firebase login

# 4. اختر مشروعك
firebase use YOUR_PROJECT_ID

# 5. انشر الوظائف
firebase deploy --only functions
```

### التحقق من النشر
```bash
# عرض السجلات
firebase functions:log

# اختبار محلي
npm run serve
```

---

## الإعداد في التطبيق

### 1. اشتراك المستخدمين في topic
في `notification_service.dart`، تأكد من استدعاء:
```dart
await subscribeToTopic('all_users');
```

### 2. حفظ FCM Token
عند تسجيل الدخول، احفظ الـ token في Firestore:
```dart
await FirebaseFirestore.instance.collection('users').doc(uid).update({
  'fcm_token': fcmToken,
});
```

---

## ملاحظات مهمة

1. **Blaze Plan مطلوب**: Cloud Functions تتطلب خطة Blaze (الدفع حسب الاستخدام)
2. **الحصص المجانية**: Firebase يوفر 2 مليون استدعاء مجاني شهرياً
3. **الأمان**: تأكد من قواعد Firestore الصحيحة
4. **المراقبة**: راقب استخدام الوظائف من Firebase Console
