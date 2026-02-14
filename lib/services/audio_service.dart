// lib/services/audio_service.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

// ═══════════════════════════════════════════════════════════════
// 🔊 AUDIO SERVICE - إدارة الأصوات
// ═══════════════════════════════════════════════════════════════
final audioService = AudioService();

class AudioService {
  // Singleton
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  // Audio Players
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _musicPlayer = AudioPlayer();

  // Settings
  bool _isSoundEnabled = true;
  bool _isMusicEnabled = true;
  bool _isVibrateEnabled = true;
  double _soundVolume = 0.7;
  double _musicVolume = 0.3;

  // Getters
  bool get isSoundEnabled => _isSoundEnabled;
  bool get isMusicEnabled => _isMusicEnabled;
  bool get isVibrateEnabled => _isVibrateEnabled;
  double get soundVolume => _soundVolume;
  double get musicVolume => _musicVolume;

  // ═══════════════════════════════════════════════════════════
  // 🚀 INITIALIZATION
  // ═══════════════════════════════════════════════════════════

  Future<void> initialize() async {
    try {
      print('🔊 Initializing Audio Service...');

      // Load settings
      await _loadSettings();

      // Set audio mode
      await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);

      // Set volumes
      await _sfxPlayer.setVolume(_soundVolume);
      await _musicPlayer.setVolume(_musicVolume);

      print('✅ Audio Service initialized');
    } catch (e) {
      print('❌ Audio Service initialization error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🎵 SOUND EFFECTS
  // ═══════════════════════════════════════════════════════════

  /// Play tap sound
  Future<void> playTap() async {
    await _playSound('tap');
    await _vibrate(light: true);
  }

  /// Play correct answer sound
  Future<void> playCorrect() async {
    await _playSound('correct');
    await _vibrate(medium: true);
  }

  /// Play wrong answer sound
  Future<void> playWrong() async {
    await _playSound('wrong');
    await _vibrate(heavy: true);
  }

  /// Play win/success sound
  Future<void> playWin() async {
    await _playSound('win');
    await _vibrate(success: true);
  }

  /// Alias for playWin for Saga system
  Future<void> playSuccess() => playWin();

  /// Play coin collection sound
  Future<void> playCoin() async {
    await _playSound('coin');
    await _vibrate(light: true);
  }

  /// Play button click sound
  Future<void> playButton() async {
    await _playSound('button');
    await _vibrate(light: true);
  }

  /// Play hint reveal sound
  Future<void> playHint() async {
    await _playSound('hint');
  }

  /// Play level up sound
  Future<void> playLevelUp() async {
    await _playSound('levelup');
    await _vibrate(success: true);
  }

  // ═══════════════════════════════════════════════════════════
  // 🎼 BACKGROUND MUSIC
  // ═══════════════════════════════════════════════════════════

  /// Play background music
  Future<void> playBackgroundMusic() async {
    if (!_isMusicEnabled) return;

    try {
      await _musicPlayer.play(
        AssetSource('sounds/background.mp3'),
      );
    } catch (e) {
      print('❌ Error playing background music: $e');
    }
  }

  /// Stop background music
  Future<void> stopBackgroundMusic() async {
    await _musicPlayer.stop();
  }

  /// Pause background music
  Future<void> pauseBackgroundMusic() async {
    await _musicPlayer.pause();
  }

  /// Resume background music
  Future<void> resumeBackgroundMusic() async {
    await _musicPlayer.resume();
  }

  // ═══════════════════════════════════════════════════════════
  // 🔧 SETTINGS
  // ═══════════════════════════════════════════════════════════

  /// Toggle sound effects
  Future<void> toggleSound() async {
    _isSoundEnabled = !_isSoundEnabled;
    await _saveSettings();

    if (_isSoundEnabled) {
      await playButton();
    }
  }

  /// Toggle background music
  Future<void> toggleMusic() async {
    _isMusicEnabled = !_isMusicEnabled;
    await _saveSettings();

    if (_isMusicEnabled) {
      await playBackgroundMusic();
    } else {
      await stopBackgroundMusic();
    }
  }

  /// Toggle vibration
  Future<void> toggleVibrate() async {
    _isVibrateEnabled = !_isVibrateEnabled;
    await _saveSettings();

    if (_isVibrateEnabled) {
      await _vibrate(light: true);
    }
  }

  /// Set sound volume
  Future<void> setSoundVolume(double volume) async {
    _soundVolume = volume.clamp(0.0, 1.0);
    await _sfxPlayer.setVolume(_soundVolume);
    await _saveSettings();
  }

  /// Set music volume
  Future<void> setMusicVolume(double volume) async {
    _musicVolume = volume.clamp(0.0, 1.0);
    await _musicPlayer.setVolume(_musicVolume);
    await _saveSettings();
  }

  // ═══════════════════════════════════════════════════════════
  // 📳 HAPTIC FEEDBACK
  // ═══════════════════════════════════════════════════════════

  Future<void> _vibrate({
    bool light = false,
    bool medium = false,
    bool heavy = false,
    bool success = false,
  }) async {
    if (!_isVibrateEnabled) return;

    try {
      if (await Vibration.hasVibrator() ?? false) {
        if (success) {
          // Success pattern: short-pause-short-pause-short
          await Vibration.vibrate(duration: 50);
          await Future.delayed(const Duration(milliseconds: 50));
          await Vibration.vibrate(duration: 50);
          await Future.delayed(const Duration(milliseconds: 50));
          await Vibration.vibrate(duration: 100);
        } else if (heavy) {
          await Vibration.vibrate(duration: 100);
        } else if (medium) {
          await Vibration.vibrate(duration: 50);
        } else if (light) {
          await Vibration.vibrate(duration: 20);
        }
      }
    } catch (e) {
      print('❌ Vibration error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🔨 PRIVATE HELPERS
  // ═══════════════════════════════════════════════════════════

  Future<void> _playSound(String soundName) async {
    if (!_isSoundEnabled) return;

    try {
      await _sfxPlayer.play(
        AssetSource('sounds/$soundName.mp3'),
      );
    } catch (e) {
      print('❌ Error playing sound $soundName: $e');
    }
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isSoundEnabled = prefs.getBool('sound_enabled') ?? true;
      _isMusicEnabled = prefs.getBool('music_enabled') ?? true;
      _isVibrateEnabled = prefs.getBool('vibrate_enabled') ?? true;
      _soundVolume = prefs.getDouble('sound_volume') ?? 0.7;
      _musicVolume = prefs.getDouble('music_volume') ?? 0.3;

      print('✅ Audio settings loaded');
    } catch (e) {
      print('❌ Error loading audio settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('sound_enabled', _isSoundEnabled);
      await prefs.setBool('music_enabled', _isMusicEnabled);
      await prefs.setBool('vibrate_enabled', _isVibrateEnabled);
      await prefs.setDouble('sound_volume', _soundVolume);
      await prefs.setDouble('music_volume', _musicVolume);
    } catch (e) {
      print('❌ Error saving audio settings: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🧹 CLEANUP
  // ═══════════════════════════════════════════════════════════

  Future<void> dispose() async {
    await _sfxPlayer.dispose();
    await _musicPlayer.dispose();
  }
}