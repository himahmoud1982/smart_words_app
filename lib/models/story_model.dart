// ═══════════════════════════════════════════════════════════════
// 📖 STORY MODEL - نموذج القصة
// ═══════════════════════════════════════════════════════════════

/// Represents a story segment in the game
class StorySegment {
  final String id;
  final int chapterNumber;
  final int levelNumber;
  final String title;
  final String titleAr;
  final String content;
  final String contentAr;
  final List<StoryCharacter> characters;
  final String? backgroundImage;
  final bool isCompleted;
  final DateTime? completedAt;

  StorySegment({
    required this.id,
    required this.chapterNumber,
    required this.levelNumber,
    required this.title,
    required this.titleAr,
    required this.content,
    required this.contentAr,
    required this.characters,
    this.backgroundImage,
    this.isCompleted = false,
    this.completedAt,
  });

  String getTitle(bool isRTL) => isRTL ? titleAr : title;
  String getContent(bool isRTL) => isRTL ? contentAr : content;

  StorySegment copyWith({
    String? id,
    int? chapterNumber,
    int? levelNumber,
    String? title,
    String? titleAr,
    String? content,
    String? contentAr,
    List<StoryCharacter>? characters,
    String? backgroundImage,
    bool? isCompleted,
    DateTime? completedAt,
  }) {
    return StorySegment(
      id: id ?? this.id,
      chapterNumber: chapterNumber ?? this.chapterNumber,
      levelNumber: levelNumber ?? this.levelNumber,
      title: title ?? this.title,
      titleAr: titleAr ?? this.titleAr,
      content: content ?? this.content,
      contentAr: contentAr ?? this.contentAr,
      characters: characters ?? this.characters,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chapterNumber': chapterNumber,
      'levelNumber': levelNumber,
      'title': title,
      'titleAr': titleAr,
      'content': content,
      'contentAr': contentAr,
      'characters': characters.map((c) => c.toJson()).toList(),
      'backgroundImage': backgroundImage,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory StorySegment.fromJson(Map<String, dynamic> json) {
    return StorySegment(
      id: json['id'] as String,
      chapterNumber: json['chapterNumber'] as int,
      levelNumber: json['levelNumber'] as int,
      title: json['title'] as String,
      titleAr: json['titleAr'] as String,
      content: json['content'] as String,
      contentAr: json['contentAr'] as String,
      characters: (json['characters'] as List)
          .map((c) => StoryCharacter.fromJson(c as Map<String, dynamic>))
          .toList(),
      backgroundImage: json['backgroundImage'] as String?,
      isCompleted: json['isCompleted'] as bool? ?? false,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }
}

/// Represents a character in the story
class StoryCharacter {
  final String id;
  final String name;
  final String nameAr;
  final String avatar;
  final String role;
  final String roleAr;

  StoryCharacter({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.avatar,
    required this.role,
    required this.roleAr,
  });

  String getName(bool isRTL) => isRTL ? nameAr : name;
  String getRole(bool isRTL) => isRTL ? roleAr : role;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameAr': nameAr,
      'avatar': avatar,
      'role': role,
      'roleAr': roleAr,
    };
  }

  factory StoryCharacter.fromJson(Map<String, dynamic> json) {
    return StoryCharacter(
      id: json['id'] as String,
      name: json['name'] as String,
      nameAr: json['nameAr'] as String,
      avatar: json['avatar'] as String,
      role: json['role'] as String,
      roleAr: json['roleAr'] as String,
    );
  }
}

/// Story progress tracking
class StoryProgress {
  final int currentChapter;
  final int currentLevel;
  final List<String> completedStoryIds;
  final int totalStories;
  final int completedStories;

  StoryProgress({
    required this.currentChapter,
    required this.currentLevel,
    required this.completedStoryIds,
    required this.totalStories,
    required this.completedStories,
  });

  double get progressPercentage => totalStories > 0 ? completedStories / totalStories : 0.0;

  StoryProgress copyWith({
    int? currentChapter,
    int? currentLevel,
    List<String>? completedStoryIds,
    int? totalStories,
    int? completedStories,
  }) {
    return StoryProgress(
      currentChapter: currentChapter ?? this.currentChapter,
      currentLevel: currentLevel ?? this.currentLevel,
      completedStoryIds: completedStoryIds ?? this.completedStoryIds,
      totalStories: totalStories ?? this.totalStories,
      completedStories: completedStories ?? this.completedStories,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentChapter': currentChapter,
      'currentLevel': currentLevel,
      'completedStoryIds': completedStoryIds,
      'totalStories': totalStories,
      'completedStories': completedStories,
    };
  }

  factory StoryProgress.fromJson(Map<String, dynamic> json) {
    return StoryProgress(
      currentChapter: json['currentChapter'] as int,
      currentLevel: json['currentLevel'] as int,
      completedStoryIds: (json['completedStoryIds'] as List).cast<String>(),
      totalStories: json['totalStories'] as int,
      completedStories: json['completedStories'] as int,
    );
  }
}

/// Predefined story segments for the game
class StoryData {
  static List<StoryCharacter> getAllCharacters() {
    return [
      StoryCharacter(
        id: 'guide',
        name: 'The Guide',
        nameAr: 'المرشد',
        avatar: '🧙‍♂️',
        role: 'Mentor',
        roleAr: 'مرشد',
      ),
      StoryCharacter(
        id: 'hero',
        name: 'The Hero',
        nameAr: 'البطل',
        avatar: '👤',
        role: 'Player',
        roleAr: 'لاعب',
      ),
      StoryCharacter(
        id: 'villain',
        name: 'The Shadow',
        nameAr: 'الظل',
        avatar: '👤‍🎨',
        role: 'Antagonist',
        roleAr: 'عدو',
      ),
      StoryCharacter(
        id: 'companion',
        name: 'Luna',
        nameAr: 'لونا',
        avatar: '🦊',
        role: 'Companion',
        roleAr: 'رفيق',
      ),
    ];
  }

  static List<StorySegment> getAllStorySegments() {
    final characters = getAllCharacters();
    final guide = characters.firstWhere((c) => c.id == 'guide');
    final hero = characters.firstWhere((c) => c.id == 'hero');
    final villain = characters.firstWhere((c) => c.id == 'villain');
    final companion = characters.firstWhere((c) => c.id == 'companion');

    return [
      // World 1: The Beginning
      StorySegment(
        id: 'story_1_1',
        chapterNumber: 1,
        levelNumber: 1,
        title: 'The Journey Begins',
        titleAr: 'بداية الرحلة',
        content: 'Welcome, brave adventurer! The world of words awaits you. Your journey begins here, where every puzzle you solve brings you closer to the truth.',
        contentAr: 'أهلاً بك أيها المغامر الشجاع! عالم الكلمات ينتظرك. تبدأ رحلتك هنا، حيث كل لغز تحله يقربك من الحقيقة.',
        characters: [guide, hero],
      ),
      StorySegment(
        id: 'story_1_5',
        chapterNumber: 1,
        levelNumber: 5,
        title: 'First Challenge',
        titleAr: 'التحدي الأول',
        content: 'You have proven yourself worthy. The path ahead splits into two. Choose wisely, for each path holds different rewards and challenges.',
        contentAr: 'لقد أثبت جدارتك. الطريق أمامك ينقسم إلى اثنين. اختر بحكمة، فكل طريق يحمل مكافآت وتحديات مختلفة.',
        characters: [guide, hero],
      ),
      StorySegment(
        id: 'story_1_10',
        chapterNumber: 1,
        levelNumber: 10,
        title: 'Secrets Revealed',
        titleAr: 'الأسرار تُكشف',
        content: 'A hidden path has been revealed! Only the most skilled word masters can unlock its secrets. Are you ready to face the unknown?',
        contentAr: 'تم الكشف عن طريق مخفي! فقط أساتذة الكلمات الأكثر مهارة يمكنهم فتح أسراره. هل أنت مستعد لمواجهة المجهول؟',
        characters: [guide, hero, companion],
      ),
      // World 2: The Journey
      StorySegment(
        id: 'story_2_1',
        chapterNumber: 2,
        levelNumber: 11,
        title: 'Into the Unknown',
        titleAr: 'دخول المجهول',
        content: 'The first world is behind you. Now, a new chapter begins. The challenges grow harder, but so do the rewards.',
        contentAr: 'العالم الأول خلفك. الآن، يبدأ فصل جديد. التحديات أصعب، لكن المكافآت أيضاً أكبر.',
        characters: [guide, hero, companion],
      ),
      StorySegment(
        id: 'story_2_10',
        chapterNumber: 2,
        levelNumber: 20,
        title: 'The Shadow Looms',
        titleAr: 'الظل يلوح',
        content: 'A dark presence watches your progress. The Shadow grows stronger with each word you master. Stay vigilant, hero.',
        contentAr: 'وجود مظل يراقب تقدمك. الظل يصبح أقوى مع كل كلمة تتقنها. كن يقظاً أيها البطل.',
        characters: [villain, hero, companion],
      ),
      // World 3: The Challenge
      StorySegment(
        id: 'story_3_1',
        chapterNumber: 3,
        levelNumber: 21,
        title: 'The Test of Skill',
        titleAr: 'اختبار المهارة',
        content: 'True mastery is tested in fire. The challenges ahead will push your word skills to their absolute limit.',
        contentAr: 'الإتقان الحقيقي يُختبر في النار. التحديات القادمة ستدفع مهاراتك في الكلمات إلى الحد المطلق.',
        characters: [guide, hero],
      ),
      StorySegment(
        id: 'story_3_10',
        chapterNumber: 3,
        levelNumber: 30,
        title: 'Breaking Point',
        titleAr: 'نقطة التحول',
        content: 'You have reached a critical moment. The path forward is unclear, but your determination lights the way.',
        contentAr: 'لقد وصلت إلى لحظة حرجة. الطريق إلى الأمام غير واضح، لكن إصرارك يضيء الطريق.',
        characters: [hero, companion],
      ),
      // World 4: The Mystery
      StorySegment(
        id: 'story_4_1',
        chapterNumber: 4,
        levelNumber: 31,
        title: 'Hidden Truths',
        titleAr: 'حقائق مخفية',
        content: 'The world holds secrets beyond imagination. Each puzzle solved reveals a piece of the greater mystery.',
        contentAr: 'العالم يحمل أسراراً تتجاوز الخيال. كل لغز محلول يكشف جزءاً من اللغز الأكبر.',
        characters: [guide, hero, villain],
      ),
      StorySegment(
        id: 'story_4_10',
        chapterNumber: 4,
        levelNumber: 40,
        title: 'The Revelation',
        titleAr: 'الكشف',
        content: 'The truth begins to surface. What you thought was a simple game is something much more profound.',
        contentAr: 'الحقيقة تبدأ في الظهور. ما كنت تعتقد أنه لعبة بسيطة هو شيء أعمق بكثير.',
        characters: [guide, hero, villain, companion],
      ),
      // World 5: The Final Battle
      StorySegment(
        id: 'story_5_1',
        chapterNumber: 5,
        levelNumber: 41,
        title: 'The Final Stand',
        titleAr: 'الموقف الأخير',
        content: 'All roads lead here. The final battle approaches. Everything you have learned will be tested.',
        contentAr: 'كل الطرق تؤدي إلى هنا. المعركة النهائية تقترب. كل ما تعلمته سيُختبر.',
        characters: [guide, hero, companion],
      ),
      StorySegment(
        id: 'story_5_10',
        chapterNumber: 5,
        levelNumber: 50,
        title: 'Victory',
        titleAr: 'النصر',
        content: 'You have conquered the world of words! But remember, every ending is a new beginning.',
        contentAr: 'لقد فتحت عالم الكلمات! لكن تذكر، كل نهاية هي بداية جديدة.',
        characters: [guide, hero, companion],
      ),
    ];
  }

  static StorySegment? getStoryForLevel(int levelNumber) {
    return getAllStorySegments().firstWhere(
      (story) => story.levelNumber == levelNumber,
      orElse: () => throw Exception('No story found for level $levelNumber'),
    );
  }

  static List<StorySegment> getStoriesForChapter(int chapterNumber) {
    final startLevel = (chapterNumber - 1) * 10 + 1;
    final endLevel = chapterNumber * 10;
    
    return getAllStorySegments().where((story) {
      return story.levelNumber >= startLevel && story.levelNumber <= endLevel;
    }).toList();
  }
}
