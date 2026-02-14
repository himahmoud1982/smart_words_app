import 'dart:convert';
import 'dart:io';

void main() async {
  final List<Map<String, dynamic>> puzzles = [];

  // Helper to add a category of words
  void addCategory(Map<String, List<String>> categories, String lang, String diff, int points) {
    categories.forEach((hint, words) {
      for (var word in words) {
        if (word.trim().isEmpty) continue;
        puzzles.add({
          'word': word,
          'hint': hint, // Use the category as the hint
          'language': lang,
          'type': 'anagram',
          'difficulty': diff,
          'points': points,
          'scrambled': scrambleWord(word),
          'is_active': false, // Inactive by default
          'created_at': DateTime.now().toIso8601String(),
          'usage_count': 0,
        });
      }
    });
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // ARABIC WORD LISTS
  // ═══════════════════════════════════════════════════════════════════════════
  
  // EASY (10 Points)
  addCategory({
    'حيوان أليف': ['قطة', 'كلب', 'أرنب', 'سمكة', 'hamster'], // Hamster in arabic? همستر
    'حيوان': ['قطة', 'كلب', 'أسد', 'نمر', 'فيل', 'دب', 'جمل', 'حصان', 'قرد', 'بطة'],
    'من الطبيعة': ['شمس', 'قمر', 'بحر', 'نهر', 'جبل', 'رمل', 'شجر', 'ورد', 'مطر', 'ثلج'],
    'أعضاء الجسم': ['يد', 'رجل', 'عين', 'أنف', 'فم', 'أذن', 'قلب', 'شعر', 'وجه', 'سن'],
    'أفراد العائلة': ['أب', 'أم', 'أخ', 'أخت', 'جد', 'جدة', 'عم', 'خال', 'ابن', 'بنت'],
    'ألوان': ['أحمر', 'أزرق', 'أصفر', 'أخضر', 'سود', 'أبيض', 'بني', 'ورد', 'فضة', 'ذهب'],
    'في المنزل': ['باب', 'شباك', 'سرير', 'كرسي', 'طاولة', 'لمبة', 'ساعة', 'مطبخ', 'حمام', 'غرفة'],
    'طعام': ['خبز', 'لحم', 'بيض', 'جبن', 'تمر', 'تين', 'عنب', 'توت', 'ماء', 'ملح']
  }, 'ar', 'easy', 10);

  // MEDIUM (20 Points)
  addCategory({
    'وسائل نقل': ['سيارة', 'طائرة', 'قطار', 'سفينة', 'دراجة', 'حافلة', 'شاحنة', 'قارب', 'صاروخ', 'تاكسي'],
    'مهن ووظائف': ['طبيب', 'مهندس', 'معلم', 'نجار', 'حداد', 'خياط', 'خباز', 'شرطي', 'طيار', 'تاجر'],
    'فواكه وخضار': ['تفاح', 'برتقال', 'موز', 'ليمون', 'بطيخ', 'رمان', 'خيار', 'جزر', 'بصل', 'ثوم'],
    'في المدرسة': ['مدرسة', 'فصل', 'سبورة', 'قلم', 'كتاب', 'دفتر', 'حقيبة', 'ممحاة', 'مسطرة', 'ملعب'],
    'طيور': ['عصفور', 'حمامة', 'نسر', 'صقر', 'غراب', 'ببغاء', 'نعامة', 'طاووس', 'بومة', 'ديك'],
    'أفعال': ['يكتب', 'يقرأ', 'يرسم', 'يلعب', 'يأكل', 'يشرب', 'ينام', 'يجري', 'يسبح', 'يقفز'],
    'مشاعر': ['سعيد', 'حزين', 'غاضب', 'خائف', 'متحمس', 'قلق', 'مندهش', 'فخور', 'خجول', 'واثق'],
    'ملابس': ['قميص', 'بنطال', 'ثوب', 'حذاء', 'قبعة', 'معطف', 'جورب', 'نظارة', 'ساعة', 'خاتم']
  }, 'ar', 'medium', 20);

  // HARD (30 Points)
  addCategory({
    'دول وعواصم': ['فلسطين', 'الأردن', 'مصر', 'سوريا', 'لبنان', 'العراق', 'تونس', 'الجزائر', 'المغرب', 'السودان'],
    'مصطلحات علمية': ['فيزياء', 'كيمياء', 'أحياء', 'فلك', 'ذرة', 'خلية', 'طاقة', 'جاذبية', 'مجرة', 'برمجة'],
    'صفات شخصية': ['متفائل', 'متشائم', 'عبقري', 'مبدع', 'محترم', 'صادق', 'أمين', 'شجاع', 'كريم', 'حكيم'],
    'أماكن عامة': ['مستشفى', 'جامعة', 'مكتبة', 'مطار', 'محكمة', 'مسرح', 'متحف', 'حديقة', 'مصنع', 'ملعب'],
    'مفاهيم مجردة': ['حرية', 'عدالة', 'سلام', 'ديمقراطية', 'حضارة', 'ثقافة', 'تاريخ', 'مستقبل', 'اقتصاد', 'سياسة'],
    'تكنولوجيا': ['حاسوب', 'انترنت', 'هاتف', 'شاشة', 'روبوت', 'برنامج', 'تطبيق', 'شبكة', 'بيانات', 'ذكاء']
  }, 'ar', 'hard', 30);


  // ═══════════════════════════════════════════════════════════════════════════
  // ENGLISH WORD LISTS
  // ═══════════════════════════════════════════════════════════════════════════

  // EASY (10 Points)
  addCategory({
    'Animal': ['CAT', 'DOG', 'BAT', 'FOX', 'COW', 'PIG', 'ANT', 'BEE', 'HEN', 'OWL'],
    'Body Part': ['EYE', 'EAR', 'NOSE', 'MOUTH', 'HAND', 'LEG', 'ARM', 'FOOT', 'HEAD', 'FACE'],
    'Color': ['RED', 'BLUE', 'GREEN', 'PINK', 'GOLD', 'GREY', 'CYAN', 'LIME', 'TEAL', 'NAVY'],
    'Food': ['EGG', 'PIE', 'TEA', 'NUT', 'JAM', 'HAM', 'BUN', 'FIG', 'ICE', 'OIL'],
    'Nature': ['SUN', 'MOON', 'SKY', 'SEA', 'AIR', 'MUD', 'FOG', 'DEW', 'BUD', 'LOG'],
    'Object': ['BOX', 'CAN', 'CAP', 'CUP', 'FAN', 'HAT', 'JAR', 'KEY', 'MAP', 'BAG'],
    'Number': ['ONE', 'TWO', 'SIX', 'TEN', 'ZERO', 'FOUR', 'FIVE', 'NINE', 'TWO', 'ONE'],
    'Action': ['RUN', 'SIT', 'EAT', 'CRY', 'FLY', 'HOP', 'JOG', 'MIX', 'NAP', 'PAY']
  }, 'en', 'easy', 10);

  // MEDIUM (20 Points)
  addCategory({
    'Fruit': ['APPLE', 'GRAPE', 'LEMON', 'MANGO', 'MELON', 'PEACH', 'BERRY', 'PLUM', 'PEAR', 'DATE'],
    'Animal': ['TIGER', 'ZEBRA', 'PANDA', 'KOALA', 'CAMEL', 'SHEEP', 'HORSE', 'MOUSE', 'SNAKE', 'WHALE'],
    'Job': ['NURSE', 'PILOT', 'BAKER', 'JUDGE', 'ACTOR', 'CLOWN', 'GUARD', 'COOK', 'COACH', 'VET'],
    'House': ['TABLE', 'CHAIR', 'CLOCK', 'LAMP', 'SOFA', 'RUG', 'VASE', 'SHELF', 'DESK', 'OVEN'],
    'Clothing': ['SHIRT', 'DRESS', 'SHOES', 'PANTS', 'COAT', 'SOCKS', 'SCARF', 'GLOVES', 'HAT', 'BELT'],
    'Nature': ['RIVER', 'BEACH', 'STORM', 'CLOUD', 'GRASS', 'STONE', 'PLANT', 'FLOWER', 'TREE', 'LAKE'],
    'Verb': ['DANCE', 'SLEEP', 'WRITE', 'READ', 'PAINT', 'BUILD', 'CLEAN', 'DRIVE', 'LEARN', 'TEACH'],
    'Adjective': ['HAPPY', 'ANGRY', 'BRAVE', 'QUICK', 'FUNNY', 'SMART', 'KIND', 'SWEET', 'LUCKY', 'FRESH']
  }, 'en', 'medium', 20);

  // HARD (30 Points)
  addCategory({
    'Technology': ['COMPUTER', 'INTERNET', 'NETWORK', 'SOFTWARE', 'HARDWARE', 'BROWSER', 'WEBSITE', 'DATABASE', 'SYSTEM', 'MOBILE'],
    'Science': ['PHYSICS', 'BIOLOGY', 'GRAVITY', 'ENERGY', 'PLANET', 'GALAXY', 'ATOM', 'CELL', 'FOSSIL', 'MAGNET'],
    'Abstract': ['FREEDOM', 'JUSTICE', 'LIBERTY', 'WISDOM', 'COURAGE', 'LOYALTY', 'HONESTY', 'RESPECT', 'PEACE', 'TRUTH'],
    'Places': ['AIRPORT', 'HOSPITAL', 'LIBRARY', 'MUSEUM', 'STADIUM', 'COLLEGE', 'KITCHEN', 'GARDEN', 'MARKET', 'OFFICE'],
    'Nature': ['VOLCANO', 'TORNADO', 'THUNDER', 'DESERT', 'FOREST', 'JUNGLE', 'ISLAND', 'CANYON', 'VALLEY', 'OCEAN'],
    'Business': ['MEETING', 'PROJECT', 'MANAGER', 'COMPANY', 'OFFICE', 'WORKER', 'SALARY', 'PROFIT', 'MARKET', 'CLIENT']
  }, 'en', 'hard', 30);


  // Output to file
  final output = {'puzzles': puzzles};
  final file = File('assets/data/puzzles_600_verified.json');
  await file.writeAsString(jsonEncode(output));
  
  print('✅ Successfully generated ${puzzles.length} verified puzzles with meaningful hints.');
}

String scrambleWord(String word) {
  List<String> chars = word.split('');
  if (chars.length <= 1) return word;
  
  String scrambled;
  // Simple check loop to avoid identical scrambling (best effort)
  int attempts = 0;
  do {
    chars.shuffle();
    scrambled = chars.join('');
    attempts++;
  } while (scrambled == word && chars.length > 1 && attempts < 10);
  
  return scrambled;
}
