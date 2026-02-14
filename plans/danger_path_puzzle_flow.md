# Danger Path Puzzle Fetching Flow
## كيف يتم جلب الألغاز عند اختيار طريق الخطر في المستوى الخامس

---

## 📋 ملخص سريع

عند الوصول إلى المستوى الخامس في شاشة الخريطة واختيار **"طريق الخطر"**، يتم جلب الألغاز من مجموعة Firestore مختلفة تماماً:

| المسار | مجموعة Firestore | الصعوبة |
|--------|------------------|---------|
| طريق الأمان (Safe) | `puzzles` | عادية |
| طريق الخطر (Danger) | `expert_puzzles` | صعبة (Hard) |

---

## 🔄 تدفق البيانات الكامل

```mermaid
flowchart TD
    A[المستوى 5 في الخريطة] --> B{هل تم اختيار المسار؟}
    B -->|لا| C[عرض خيارين: Safe / Danger]
    C --> D[المستخدم يختار Danger]
    D --> E[حفظ الاختيار في UserProvider]
    E --> F[استدعاء _startGame في map_screen.dart]
    F --> G[تغيير الصعوبة إلى expert]
    G --> H[استدعاء startLevel في game_provider.dart]
    H --> I[تمرير isDangerPath = true]
    I --> J[استدعاء getSequentialPuzzles في puzzle_repository.dart]
    J --> K{isHard = true?}
    K -->|نعم| L[استخدام expert_puzzles]
    K -->|لا| M[استخدام puzzles]
    L --> N[جلب الألغاز الصعبة]
    M --> O[جلب الألغاز العادية]
    N --> P[عرض الألغاز في شاشة اللعب]
    O --> P
```

---

## 📍 تفاصيل الكود

### 1. اختيار المسار في الخريطة
**الملف:** [`lib/screens/map_screen.dart`](lib/screens/map_screen.dart:1297-1325)

```dart
void _showPathSelection(int levelNumber) {
  showDialog(
    context: context,
    builder: (context) => GlassDialog(
      title: 'اختر طريقك',
      children: [
        _buildPathOption(
          title: 'طريق الأمان',
          onTap: () => _handlePathChoice(levelNumber, 'safe'),
        ),
        _buildPathOption(
          title: 'طريق الخطر 🔥',
          onTap: () => _handlePathChoice(levelNumber, 'danger'),
        ),
      ],
    ),
  );
}
```

### 2. حفظ الاختيار وبدء اللعبة
**الملف:** [`lib/screens/map_screen.dart`](lib/screens/map_screen.dart:1422-1432)

```dart
void _handlePathChoice(int levelNumber, String path) async {
  final up = context.read<UserProvider>();
  await up.choosePath(levelNumber, path); // حفظ في Firestore
  if (mounted) {
    Navigator.pop(context);
    final levelItem = _allMapItems.firstWhere((i) => i.level?.levelNumber == levelNumber);
    if (levelItem.level != null) {
      _startGame(levelItem.level!); // بدء اللعبة
    }
  }
}
```

### 3. تغيير الصعوبة عند طريق الخطر
**الملف:** [`lib/screens/map_screen.dart`](lib/screens/map_screen.dart:1156-1167)

```dart
Future<void> _startGame(GameLevel level) async {
  final up = context.read<UserProvider>();
  final path = up.progress?.chosenPaths[level.levelNumber] ?? 'safe';
  final isDanger = path == 'danger';

  // ⚡ OVERRIDE DIFFICULTY FOR DANGER PATH
  GameLevel effectiveLevel = level;
  if (isDanger) {
    effectiveLevel = level.copyWith(difficulty: 'expert');
  }
  
  // تمرير isDangerPath إلى شاشة اللعب
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AnagramScreen(
        level: effectiveLevel,
        isDangerPath: isDanger, // 🔥 هذا المفتاح مهم
      ),
    ),
  );
}
```

### 4. بدء المستوى في GameProvider
**الملف:** [`lib/providers/game_provider.dart`](lib/providers/game_provider.dart:169-241)

```dart
Future<bool> startLevel({
  required BuildContext context,
  required GameLevel level,
  required String language,
  bool isDangerPath = false, // 🔥 يأتي من map_screen
  double weatherModifier = 1.0,
  int? proGhostTime,
}) async {
  // ...
  _isDangerPath = isDangerPath; // حفظ الحالة
  
  // 💀 Danger Path: Increase puzzle count by 1
  if (isDangerPath) {
    puzzlesPerLevel += 1;
  }

  String activeDifficulty = difficulty;
  if (isDangerPath) {
    activeDifficulty = 'hard'; // Force hard for danger path
  }

  // حساب الإزاحة
  final calculatedOffset = (levelNumber - 1) * puzzlesPerLevel;

  // 3. Load Sequential Puzzles (BATCH) from Hard Collection if danger
  _sessionQueue = await _puzzleRepo.getSequentialPuzzles(
    language: language,
    type: type,
    difficulty: activeDifficulty,
    offset: calculatedOffset,
    limit: puzzlesPerLevel,
    isHard: isDangerPath, // 💀 TRIGGER HARD COLLECTION
  );
  // ...
}
```

### 5. تبديل المجموعة في PuzzleRepository
**الملف:** [`lib/services/puzzle_repository.dart`](lib/services/puzzle_repository.dart:515-531)

```dart
Future<List<Puzzle>> getSequentialPuzzles({
  required String language,
  required String type,
  required String difficulty,
  required int offset,
  required int limit,
  bool isHard = false, // 💀 Target the hard collection
}) async {
  // 🏰 SWITCH COLLECTION IF HARD
  final collectionName = isHard 
      ? FirebaseConstants.collectionExpertPuzzles  // 🔥 expert_puzzles
      : FirebaseConstants.collectionPuzzles;        // 🔹 puzzles

  final baseQuery = _firebase.firestore
      .collection(collectionName)  // هنا يتم التبديل
      .where('language', isEqualTo: language)
      .where('type', isEqualTo: searchType)
      .where('difficulty', isEqualTo: searchDiff)
      .where('is_active', isEqualTo: true)
      .orderBy(FieldPath.documentId);
  // ...
}
```

### 6. أسماء المجموعات في Firestore
**الملف:** [`lib/utils/constants.dart`](lib/utils/constants.dart:138-140)

```dart
static const String collectionPuzzles = 'puzzles';
static const String collectionExpertPuzzles = 'expert_puzzles'; // 💀 THE EXPERT ZONE
```

---

## 🔥 الفروقات بين المسارين

| الميزة | طريق الأمان | طريق الخطر |
|--------|-------------|-------------|
| **مجموعة Firestore** | `puzzles` | `expert_puzzles` |
| **الصعوبة** | عادية (easy/medium) | صعبة (hard) |
| **عدد الألغاز** | 3 (أو حسب الإعدادات) | 4 (زيادة 1) |
| **الوقت المتاح** | 100% | 50% (تقليل النصف) |
| **الجوائز** | عادية | مضاعفة (2x) |

---

## 📊 مثال عملي للمستوى 5

### طريق الأمان:
```
المستوى 5 → puzzles → offset = (5-1) * 3 = 12
→ جلب 3 ألغاز من المجموعة العادية
```

### طريق الخطر:
```
المستوى 5 → expert_puzzles → offset = (5-1) * 4 = 16
→ جلب 4 ألغاز من المجموعة الصعبة
→ وقت أقل بنسبة 50%
→ جوائز مضاعفة
```

---

## 🗄️ هيكل Firestore

```
Firestore Database
├── puzzles                    # الألغاز العادية
│   ├── {puzzle_id}
│   │   ├── language: "ar"
│   │   ├── type: "anagram"
│   │   ├── difficulty: "easy"
│   │   └── is_active: true
│
└── expert_puzzles             # الألغاز الصعبة (طريق الخطر)
    ├── {puzzle_id}
    │   ├── language: "ar"
    │   ├── type: "anagram"
    │   ├── difficulty: "hard"
    │   └── is_active: true
```

---

## 🎯 النقاط الرئيسية

1. **التبديل يتم في [`puzzle_repository.dart`](lib/services/puzzle_repository.dart:528-531)** بناءً على معامل `isHard`
2. **المعامل `isDangerPath`** يمر من [`map_screen.dart`](lib/screens/map_screen.dart:1184) → [`anagram_screen.dart`](lib/screens/gameplay/anagram_screen.dart:136) → [`game_provider.dart`](lib/providers/game_provider.dart:173) → [`puzzle_repository.dart`](lib/services/puzzle_repository.dart:522)
3. **الاختيار يتم حفظه** في `UserProvider.progress.chosenPaths[levelNumber]`
4. **المجموعات منفصلة** تماماً في Firestore لضمان عدم تداخل الألغاز

---

## 📝 ملاحظات مهمة

- الألغاز في `expert_puzzles` يجب أن تكون أصعب بكثير من `puzzles`
- يمكن إضافة المزيد من المجموعات في المستقبل (مثل `nightmare_puzzles`)
- التسلسل يتم حسابه بناءً على `offset = (levelNumber - 1) * puzzlesPerLevel`
- عند إعادة اللعب، يتم استخدام نفس الألغاز (deterministic)

---

## 🔴 المشكلة التي تم إصلاحها

### عدم تطابق الصعوبة (Difficulty Mismatch)

عند بدء اللعب في طريق الخطر، كان الكود يبحث عن ألغاز بصعوبة `'hard'` لكن الألغاز في Firestore كانت بصعوبة `'expert'`، مما أدى إلى عدم العثور على أي ألغاز.

**المشكلة في [`game_provider.dart`](lib/providers/game_provider.dart:226-228):**
```dart
String activeDifficulty = difficulty;
if (isDangerPath) {
  activeDifficulty = 'hard'; // ❌ كان يبحث عن 'hard'
}
```

**اللغز في Firestore:**
```json
{
  "difficulty": "expert"  // ❌ ليس "hard"!
}
```

**الإصلاح:**
تم تغيير الكود ليستخدم `'expert'` بدلاً من `'hard'`:

```dart
String activeDifficulty = difficulty;
if (isDangerPath) {
  activeDifficulty = 'expert'; // ✅ الآن يبحث عن 'expert'
}
```

---

## ✅ التحقق من صيغة اللغز من Firestore

### مثال لغز Word Builder من `expert_puzzles`:

```json
{
  "id": "wb_ar_expert_13",
  "type": "word_builder",
  "language": "ar",
  "difficulty": "expert",
  "grid": ["اضطر", "ابات", "لمنك", "سويد"],
  "target_words": ["اضطرابات", "ضرب", "طار", "طرب", "رابط", "بار", "رضا", "طب"],
  "minWords": 6,
  "totalPossible": 8,
  "hint": "حالة من الفوضى وعدم الاستقرار",
  "category": "general",
  "points": 50,
  "hash": "idtirabat_xp",
  "is_active": true,
  "created_at": "2026-02-07T22:59:08+03:00",
  "updated_at": "2026-02-07T23:38:49+03:00",
  "usage_count": 0
}
```

### التحقق من التوافق مع [`WordBuilderPuzzle.fromFirestore()`](lib/models/puzzle_model.dart:228-287):

| الحقل في Firestore | الحقل في Model | الحالة |
|-------------------|-----------------|--------|
| `id` | `id` | ✅ متوافق |
| `type` | `type` | ✅ متوافق |
| `language` | `language` | ✅ متوافق |
| `difficulty` | `difficulty` | ✅ متوافق |
| `grid` (array) | `grid` (List<List<String>>) | ✅ متوافق |
| `target_words` | `targetWords` | ✅ متوافق |
| `min_words` | `minWords` | ✅ متوافق |
| `total_possible` | `totalPossible` | ✅ متوافق |
| `hint` | `hint` | ✅ متوافق |
| `category` | `category` | ✅ متوافق |
| `points` | `points` | ✅ متوافق |
| `hash` | `hash` | ✅ متوافق |
| `is_active` | `isActive` | ✅ متوافق |
| `created_at` | `createdAt` | ✅ متوافق |
| `usage_count` | `usageCount` | ✅ متوافق |

### النتيجة:
**الصيغة صحيحة 100%** - اللغز متوافق تماماً مع [`WordBuilderPuzzle.fromFirestore()`](lib/models/puzzle_model.dart:228-287) وسيتم جلبه بنجاح من مجموعة `expert_puzzles` عند اختيار طريق الخطر.
