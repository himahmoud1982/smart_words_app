import 'package:flutter/services.dart';
import '../../services/audio_service.dart';

class MapAudioController {
  static final MapAudioController _instance = MapAudioController._internal();
  factory MapAudioController() => _instance;
  MapAudioController._internal();

  final AudioService _audioService = AudioService();

  void playNodeTap() {
    HapticFeedback.lightImpact();
    // _audioService.playSound('tap_node.mp3'); 
  }

  void playLevelUnlock() {
    HapticFeedback.heavyImpact();
    _audioService.playSuccess(); // Reuse existing success sound
  }

  void playChapterComplete() {
    HapticFeedback.mediumImpact();
    // _audioService.playSound('chapter_complete.mp3');
  }

  void playScrollTick() {
    // Very subtle sound for scrolling
    // HapticFeedback.selectionClick();
  }
}
