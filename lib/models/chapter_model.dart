import 'package:flutter/material.dart';
import 'level_model.dart';

class Chapter {
  final String id;
  final int chapterNumber;
  final String title;
  final Color themeColor;
  final List<GameLevel> levels;

  Chapter({
    required this.id,
    required this.chapterNumber,
    required this.title,
    required this.themeColor,
    required this.levels,
  });

  factory Chapter.fromMap(Map<String, dynamic> map, {String? id}) {
    return Chapter(
      id: id ?? map['id'] ?? '',
      chapterNumber: map['chapter_number'] ?? 0,
      title: map['title'] ?? '',
      themeColor: Color(int.parse(map['theme_color'] ?? '0xFF4CAF50')),
      levels: (map['levels'] as List<dynamic>?)
              ?.map((l) => GameLevel.fromMap(l as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chapter_number': chapterNumber,
      'title': title,
      'theme_color': '0x${themeColor.value.toRadixString(16).toUpperCase()}',
      'levels': levels.map((l) => l.toMap()).toList(),
    };
  }
}
