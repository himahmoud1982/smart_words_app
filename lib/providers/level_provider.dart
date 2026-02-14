import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chapter_model.dart';
import '../models/level_model.dart';
import '../models/game_config_model.dart';
import '../services/admin_service.dart';
import '../services/config_repository.dart';
import '../services/puzzle_repository.dart';

class LevelProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Chapter> _chapters = [];
  bool _isLoading = false;

  List<Chapter> get chapters => _chapters;
  bool get isLoading => _isLoading;
  int _totalLevels = 0;
  int get totalLevels => _totalLevels;

  // Initialize and load data
  Future<void> loadChapters() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore.collection('chapters')
          .orderBy('chapter_number')
          .get();

      _chapters = snapshot.docs
          .map((doc) => Chapter.fromMap(doc.data(), id: doc.id))
          .toList();
      
      print('✅ Loaded ${_chapters.length} chapters');
      await calculateTotalLevels();
    } catch (e) {
      print('❌ Error loading chapters: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Calculates total levels based on puzzles available
  Future<int> calculateTotalLevels() async {
    try {
      final puzzleRepo = PuzzleRepository();
      final configRepo = ConfigRepository();
      
      final totalPuzzles = await AdminService().getTotalPuzzlesCount();
      final config = await configRepo.getConfig();
      final puzzlesPerLevel = config.gameSettings.puzzlesPerLevel;
      
      if (puzzlesPerLevel > 0) {
        _totalLevels = (totalPuzzles / puzzlesPerLevel).floor();
        if (_totalLevels == 0 && totalPuzzles > 0) _totalLevels = 1;
      } else {
        _totalLevels = totalPuzzles;
      }
      
      print('📊 Dynamic Levels: $totalPuzzles puzzles / $puzzlesPerLevel per level = $_totalLevels levels');
      notifyListeners();
      return _totalLevels;
    } catch (e) {
      print('❌ Error calculating total levels: $e');
      return _chapters.expand((c) => c.levels).length;
    }
  }

  // Get difficulty and type for a specific level number
  GameLevel? getLevelInfo(int levelNumber) {
    for (var chapter in _chapters) {
      for (var level in chapter.levels) {
        if (level.levelNumber == levelNumber) {
          return level;
        }
      }
    }
    return null;
  }

  // Determine which chapter a level belongs to
  Chapter? getChapterForLevel(int levelNumber) {
    for (var chapter in _chapters) {
      if (chapter.levels.any((l) => l.levelNumber == levelNumber)) {
        return chapter;
      }
    }
    return null;
  }

  // Check if a level is unlocked for a user
  bool isLevelUnlocked(int levelNumber, int userCurrentLevel) {
    // Standard saga logic: level is unlocked if it's <= user's current progress
    return levelNumber <= userCurrentLevel;
  }

  // Check if it's a boss level (e.g. 10th and 20th of a chapter)
  bool isBossLevel(int levelNumber) {
    final chapter = getChapterForLevel(levelNumber);
    if (chapter == null) return false;
    
    // Find index in chapter
    int indexInChapter = chapter.levels.indexWhere((l) => l.levelNumber == levelNumber) + 1;
    return indexInChapter == 10 || indexInChapter == 20;
  }

  /// Uploads a list of chapters to Firestore using a batch for efficiency.
  Future<void> uploadChaptersToFirestore(List<Chapter> chapters) async {
    _isLoading = true;
    notifyListeners();

    try {
      final WriteBatch batch = _firestore.batch();
      
      for (var chapter in chapters) {
        final docRef = _firestore.collection('chapters').doc(chapter.id);
        batch.set(docRef, chapter.toMap());
      }

      await batch.commit();
      print('✅ Successfully uploaded ${chapters.length} chapters to Firestore');
    } catch (e) {
      print('❌ Error uploading chapters: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void addChapter(Chapter chapter) {
    if (!_chapters.any((c) => c.id == chapter.id)) {
      _chapters.add(chapter);
      notifyListeners();
    }
  }
}
