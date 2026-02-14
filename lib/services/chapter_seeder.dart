import 'package:flutter/material.dart';
import '../models/chapter_model.dart';
import '../models/level_model.dart';

class ChapterSeeder {
  static List<Chapter> generateInitialChapters() {
    final List<Chapter> chapters = [];

    // Chapter 1: The Beginning (Easy, 3-4 letters)
    chapters.add(Chapter(
      id: 'chapter_1',
      chapterNumber: 1,
      title: 'البداية',
      themeColor: Colors.blue,
      levels: List.generate(20, (i) {
        final levelNum = i + 1;
        return GameLevel(
          id: 'l1_$levelNum',
          levelNumber: levelNum,
          type: levelNum % 2 == 0 ? 'anagram' : 'word_builder',
          difficulty: 'easy',
          starRequirement: 0,
          rewards: {'coins': 50, 'xp': 100},
        );
      }),
    ));

    // Chapter 2: Desert Oasis (Medium, 4-5 letters)
    chapters.add(Chapter(
      id: 'chapter_2',
      chapterNumber: 2,
      title: 'واحة الصحراء',
      themeColor: Colors.orange,
      levels: List.generate(20, (i) {
        final levelNum = i + 21;
        return GameLevel(
          id: 'l2_$levelNum',
          levelNumber: levelNum,
          type: levelNum % 3 == 0 ? 'word_builder' : 'anagram',
          difficulty: levelNum > 30 ? 'medium' : 'easy',
          starRequirement: 1,
          rewards: {'coins': 75, 'xp': 150},
        );
      }),
    ));

    // Chapter 3: Ancient Ruins
    chapters.add(Chapter(
      id: 'chapter_3',
      chapterNumber: 3,
      title: 'الآثار القديمة',
      themeColor: Colors.teal,
      levels: List.generate(20, (i) {
        final levelNum = i + 41;
        return GameLevel(
          id: 'l3_$levelNum',
          levelNumber: levelNum,
          type: 'anagram',
          difficulty: 'medium',
          starRequirement: 1,
          rewards: {'coins': 100, 'xp': 200},
        );
      }),
    ));

    // Chapter 4: Hidden Garden
    chapters.add(Chapter(
      id: 'chapter_4',
      chapterNumber: 4,
      title: 'الحديقة المخفية',
      themeColor: Colors.green,
      levels: List.generate(20, (i) {
        final levelNum = i + 61;
        return GameLevel(
          id: 'l4_$levelNum',
          levelNumber: levelNum,
          type: 'word_builder',
          difficulty: levelNum > 70 ? 'hard' : 'medium',
          starRequirement: 2,
          rewards: {'coins': 125, 'xp': 250},
        );
      }),
    ));

    // Chapter 5: Frozen Peaks (Hard)
    chapters.add(Chapter(
      id: 'chapter_5',
      chapterNumber: 5,
      title: 'القمم المتجمدة',
      themeColor: Colors.lightBlueAccent,
      levels: List.generate(20, (i) {
        final levelNum = i + 81;
        return GameLevel(
          id: 'l5_$levelNum',
          levelNumber: levelNum,
          type: 'anagram',
          difficulty: 'hard',
          starRequirement: 2,
          rewards: {'coins': 150, 'xp': 300},
        );
      }),
    ));

    return chapters;
  }

  // Helper to directly seed the provider (legacy compatibility)
  static Future<void> seedInitialChapters() async {
    // This is handled by LevelProvider or MapScreen now
    // But keeping it for HomeScreen compatibility
    return;
  }
}
