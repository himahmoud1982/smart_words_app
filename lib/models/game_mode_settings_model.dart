// lib/models/game_mode_settings_model.dart

/// Model for game mode settings (Anagram, Word Builder, etc.)
class GameModeSettings {
  final String type; // 'anagram' or 'word_builder'
  final bool isEnabled;
  final Map<String, dynamic> settings;

  GameModeSettings({
    required this.type,
    this.isEnabled = true,
    required this.settings,
  });

  factory GameModeSettings.fromMap(Map<String, dynamic> map) {
    return GameModeSettings(
      type: map['type'] ?? '',
      isEnabled: map['is_enabled'] ?? true,
      settings: Map<String, dynamic>.from(map['settings'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'is_enabled': isEnabled,
      'settings': settings,
    };
  }

  GameModeSettings copyWith({
    String? type,
    bool? isEnabled,
    Map<String, dynamic>? settings,
  }) {
    return GameModeSettings(
      type: type ?? this.type,
      isEnabled: isEnabled ?? this.isEnabled,
      settings: settings ?? this.settings,
    );
  }
}

/// Anagram-specific settings
class AnagramSettings {
  final int minWordLength;
  final int maxWordLength;
  final bool allowHints;
  final int maxAttempts;
  final int noHintBonusPoints;
  final int hintPenaltyPoints;

  AnagramSettings({
    this.minWordLength = 3,
    this.maxWordLength = 10,
    this.allowHints = true,
    this.maxAttempts = 5,
    this.noHintBonusPoints = 20,
    this.hintPenaltyPoints = 5,
  });

  factory AnagramSettings.fromMap(Map<String, dynamic> map) {
    return AnagramSettings(
      minWordLength: (map['min_word_length'] as num?)?.toInt() ?? 3,
      maxWordLength: (map['max_word_length'] as num?)?.toInt() ?? 10,
      allowHints: map['allow_hints'] ?? true,
      maxAttempts: (map['max_attempts'] as num?)?.toInt() ?? 5,
      noHintBonusPoints: (map['no_hint_bonus_points'] as num?)?.toInt() ?? 20,
      hintPenaltyPoints: (map['hint_penalty_points'] as num?)?.toInt() ?? 5,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'min_word_length': minWordLength,
      'max_word_length': maxWordLength,
      'allow_hints': allowHints,
      'max_attempts': maxAttempts,
      'no_hint_bonus_points': noHintBonusPoints,
      'hint_penalty_points': hintPenaltyPoints,
    };
  }

  AnagramSettings copyWith({
    int? minWordLength,
    int? maxWordLength,
    bool? allowHints,
    int? maxAttempts,
    int? noHintBonusPoints,
    int? hintPenaltyPoints,
  }) {
    return AnagramSettings(
      minWordLength: minWordLength ?? this.minWordLength,
      maxWordLength: maxWordLength ?? this.maxWordLength,
      allowHints: allowHints ?? this.allowHints,
      maxAttempts: maxAttempts ?? this.maxAttempts,
      noHintBonusPoints: noHintBonusPoints ?? this.noHintBonusPoints,
      hintPenaltyPoints: hintPenaltyPoints ?? this.hintPenaltyPoints,
    );
  }
}

/// Word Builder-specific settings
class WordBuilderSettings {
  final String gridSize; // '3x3', '4x4', '5x5'
  final int minWords;
  final int bonusPointsPerWord;
  final int bonusWordReward;
  final bool allowDiagonal;
  final int extraTimePerWord;
  final int pointsPerWord;
  final int noHintBonusPoints;
  final int hintPenaltyPoints;

  WordBuilderSettings({
    this.gridSize = '4x4',
    this.minWords = 3,
    this.bonusPointsPerWord = 5,
    this.bonusWordReward = 2,
    this.allowDiagonal = true,
    this.extraTimePerWord = 10,
    this.pointsPerWord = 10,
    this.noHintBonusPoints = 20,
    this.hintPenaltyPoints = 5,
  });

  factory WordBuilderSettings.fromMap(Map<String, dynamic> map) {
    return WordBuilderSettings(
      gridSize: map['grid_size'] ?? '4x4',
      minWords: (map['min_words'] as num?)?.toInt() ?? 3,
      bonusPointsPerWord: (map['bonus_points_per_word'] as num?)?.toInt() ?? 5,
      bonusWordReward: (map['bonus_word_reward'] as num?)?.toInt() ?? 2,
      allowDiagonal: map['allow_diagonal'] ?? true,
      extraTimePerWord: (map['extra_time_per_word'] as num?)?.toInt() ?? 10,
      pointsPerWord: (map['points_per_word'] as num?)?.toInt() ?? 10,
      noHintBonusPoints: (map['no_hint_bonus_points'] as num?)?.toInt() ?? 20,
      hintPenaltyPoints: (map['hint_penalty_points'] as num?)?.toInt() ?? 5,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'grid_size': gridSize,
      'min_words': minWords,
      'bonus_points_per_word': bonusPointsPerWord,
      'bonus_word_reward': bonusWordReward,
      'allow_diagonal': allowDiagonal,
      'extra_time_per_word': extraTimePerWord,
      'points_per_word': pointsPerWord,
      'no_hint_bonus_points': noHintBonusPoints,
      'hint_penalty_points': hintPenaltyPoints,
    };
  }

  WordBuilderSettings copyWith({
    String? gridSize,
    int? minWords,
    int? bonusPointsPerWord,
    int? bonusWordReward,
    bool? allowDiagonal,
    int? extraTimePerWord,
    int? pointsPerWord,
    int? noHintBonusPoints,
    int? hintPenaltyPoints,
  }) {
    return WordBuilderSettings(
      gridSize: gridSize ?? this.gridSize,
      minWords: minWords ?? this.minWords,
      bonusPointsPerWord: bonusPointsPerWord ?? this.bonusPointsPerWord,
      bonusWordReward: bonusWordReward ?? this.bonusWordReward,
      allowDiagonal: allowDiagonal ?? this.allowDiagonal,
      extraTimePerWord: extraTimePerWord ?? this.extraTimePerWord,
      pointsPerWord: pointsPerWord ?? this.pointsPerWord,
      noHintBonusPoints: noHintBonusPoints ?? this.noHintBonusPoints,
      hintPenaltyPoints: hintPenaltyPoints ?? this.hintPenaltyPoints,
    );
  }
}

/// Settings template for quick configuration
class SettingsTemplate {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final String descriptionAr;
  final Map<String, dynamic> anagramSettings;
  final Map<String, dynamic> wordBuilderSettings;
  final Map<String, dynamic> difficultySettings;
  final Map<String, dynamic> pointsSettings;

  SettingsTemplate({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.description,
    required this.descriptionAr,
    required this.anagramSettings,
    required this.wordBuilderSettings,
    required this.difficultySettings,
    required this.pointsSettings,
  });

  factory SettingsTemplate.fromMap(Map<String, dynamic> map) {
    return SettingsTemplate(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      nameAr: map['name_ar'] ?? '',
      description: map['description'] ?? '',
      descriptionAr: map['description_ar'] ?? '',
      anagramSettings: Map<String, dynamic>.from(map['anagram_settings'] ?? {}),
      wordBuilderSettings: Map<String, dynamic>.from(map['word_builder_settings'] ?? {}),
      difficultySettings: Map<String, dynamic>.from(map['difficulty_settings'] ?? {}),
      pointsSettings: Map<String, dynamic>.from(map['points_settings'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'name_ar': nameAr,
      'description': description,
      'description_ar': descriptionAr,
      'anagram_settings': anagramSettings,
      'word_builder_settings': wordBuilderSettings,
      'difficulty_settings': difficultySettings,
      'points_settings': pointsSettings,
    };
  }

  // Predefined templates
  static SettingsTemplate get easyMode => SettingsTemplate(
    id: 'easy_mode',
    name: 'Easy Mode',
    nameAr: 'وضع سهل',
    description: 'Relaxed settings for casual players',
    descriptionAr: 'إعدادات مريحة للاعبين العاديين',
    anagramSettings: {
      'min_word_length': 3,
      'max_word_length': 6,
      'allow_hints': true,
      'max_attempts': 10,
      'no_hint_bonus_points': 20,
      'hint_penalty_points': 5,
    },
    wordBuilderSettings: {
      'grid_size': '3x3',
      'min_words': 2,
      'bonus_points_per_word': 10,
      'allow_diagonal': true,
      'extra_time_per_word': 15,
      'points_per_word': 15,
      'no_hint_bonus_points': 30,
      'hint_penalty_points': 2,
    },
    difficultySettings: {
      'easy': {'time_limit': 180},
      'medium': {'time_limit': 120},
      'hard': {'time_limit': 90},
    },
    pointsSettings: {
      'easy': 10,
      'medium': 20,
      'hard': 30,
    },
  );

  static SettingsTemplate get balanced => SettingsTemplate(
    id: 'balanced',
    name: 'Balanced',
    nameAr: 'متوازن',
    description: 'Balanced settings for most players',
    descriptionAr: 'إعدادات متوازنة لمعظم اللاعبين',
    anagramSettings: {
      'min_word_length': 4,
      'max_word_length': 8,
      'allow_hints': true,
      'max_attempts': 6,
      'no_hint_bonus_points': 20,
      'hint_penalty_points': 5,
    },
    wordBuilderSettings: {
      'grid_size': '4x4',
      'min_words': 3,
      'bonus_points_per_word': 5,
      'allow_diagonal': true,
      'extra_time_per_word': 10,
      'points_per_word': 10,
      'no_hint_bonus_points': 20,
      'hint_penalty_points': 5,
    },
    difficultySettings: {
      'easy': {'time_limit': 120},
      'medium': {'time_limit': 90},
      'hard': {'time_limit': 60},
    },
    pointsSettings: {
      'easy': 10,
      'medium': 20,
      'hard': 30,
    },
  );

  static SettingsTemplate get hardcore => SettingsTemplate(
    id: 'hardcore',
    name: 'Hardcore',
    nameAr: 'صعب جداً',
    description: 'Challenging settings for hard players',
    descriptionAr: 'إعدادات صعبة للاعبين المحترفين',
    anagramSettings: {
      'min_word_length': 5,
      'max_word_length': 12,
      'allow_hints': false,
      'max_attempts': 3,
      'no_hint_bonus_points': 50,
      'hint_penalty_points': 10,
    },
    wordBuilderSettings: {
      'grid_size': '5x5',
      'min_words': 5,
      'bonus_points_per_word': 3,
      'allow_diagonal': false,
      'extra_time_per_word': 5,
      'points_per_word': 5,
      'no_hint_bonus_points': 50,
      'hint_penalty_points': 10,
    },
    difficultySettings: {
      'easy': {'time_limit': 90},
      'medium': {'time_limit': 60},
      'hard': {'time_limit': 45},
    },
    pointsSettings: {
      'easy': 15,
      'medium': 30,
      'hard': 50,
    },
  );

  static List<SettingsTemplate> get predefinedTemplates => [
    easyMode,
    balanced,
    hardcore,
  ];
}
