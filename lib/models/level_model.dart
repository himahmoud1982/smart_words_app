import 'package:cloud_firestore/cloud_firestore.dart';

class GameLevel {
  final String id;
  final int levelNumber;
  final String type; // 'anagram' or 'word_builder'
  final String difficulty; // 'easy', 'medium', 'hard'
  final int starRequirement; // stars needed to unlock if using a non-linear path
  final Map<String, int> rewards; // e.g. {'coins': 50, 'xp': 100}

  GameLevel({
    required this.id,
    required this.levelNumber,
    required this.type,
    required this.difficulty,
    this.starRequirement = 0,
    this.rewards = const {},
  });

  factory GameLevel.fromMap(Map<String, dynamic> map, {String? id}) {
    return GameLevel(
      id: id ?? map['id'] ?? '',
      levelNumber: map['level_number'] ?? 0,
      type: map['type'] ?? 'anagram',
      difficulty: map['difficulty'] ?? 'easy',
      starRequirement: map['star_requirement'] ?? 0,
      rewards: Map<String, int>.from(map['rewards'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'level_number': levelNumber,
      'type': type,
      'difficulty': difficulty,
      'star_requirement': starRequirement,
      'rewards': rewards,
    };
  }

  GameLevel copyWith({
    String? id,
    int? levelNumber,
    String? type,
    String? difficulty,
    int? starRequirement,
    Map<String, int>? rewards,
  }) {
    return GameLevel(
      id: id ?? this.id,
      levelNumber: levelNumber ?? this.levelNumber,
      type: type ?? this.type,
      difficulty: difficulty ?? this.difficulty,
      starRequirement: starRequirement ?? this.starRequirement,
      rewards: rewards ?? this.rewards,
    );
  }
}
