import 'dart:io';
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_fonts/google_fonts.dart';

class SocialShareService {
  static final ScreenshotController _screenshotController = ScreenshotController();

  /// Share a level success card
  static Future<void> shareLevelSuccess({
    required BuildContext context,
    required int levelNumber,
    required int score,
    required int stars,
  }) async {
    final shareCard = Container(
      width: 400,
      height: 600,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.star, color: Colors.amber, size: 80),
          const SizedBox(height: 20),
          Text(
            'LEVEL $levelNumber COMPLETE!',
            textAlign: TextAlign.center,
            style: GoogleFonts.blackOpsOne(fontSize: 36, color: Colors.white),
          ),
          const SizedBox(height: 40),
          Text(
            'SCORE: $score',
            style: GoogleFonts.blackOpsOne(fontSize: 48, color: Colors.white),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) => Icon(
              Icons.star, 
              color: i < stars ? Colors.amber : Colors.white24,
              size: 40,
            )),
          ),
          const Spacer(),
          const Text(
            'Can you beat my score?',
            style: TextStyle(color: Colors.white70, fontSize: 18),
          ),
          const SizedBox(height: 20),
          const Text(
            '#SmartWords #WordPuzzle',
            style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );

    try {
      final image = await _screenshotController.captureFromWidget(shareCard);
      final directory = (await getTemporaryDirectory()).path;
      final file = await File('$directory/level_success.png').create();
      await file.writeAsBytes(image);
      await Share.shareXFiles([XFile(file.path)], text: 'I just completed Level $levelNumber in Smart Words!');
    } catch (e) {
      print('❌ Error sharing level success: $e');
    }
  }

  /// Share a victory card
  static Future<void> shareVictory({
    required BuildContext context,
    required String playerName,
    required int playerScore,
    required String opponentName,
    required int opponentScore,
    String? message,
  }) async {
    // 1. Create a hidden widget for the share card
    final shareCard = Container(
      width: 400,
      height: 600,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.emoji_events, color: Colors.amber, size: 80),
          const SizedBox(height: 20),
          Text(
            'VICTORY!',
            style: GoogleFonts.blackOpsOne(fontSize: 48, color: Colors.white),
          ),
          const SizedBox(height: 40),
          _buildScoreRow(playerName, playerScore, Colors.blueAccent),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text('VS', style: TextStyle(color: Colors.white54, fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          _buildScoreRow(opponentName, opponentScore, Colors.redAccent),
          const Spacer(),
          Text(
            message ?? 'Check out my win in Smart Words!',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 18),
          ),
          const SizedBox(height: 20),
          const Text(
            '#SmartWords #WordPuzzle',
            style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );

    try {
      // 2. Capture the widget as an image
      final image = await _screenshotController.captureFromWidget(
        shareCard,
        delay: const Duration(milliseconds: 100),
      );

      // 3. Save to temporary directory
      final directory = (await getTemporaryDirectory()).path;
      final imagePath = await File('$directory/victory_share.png').create();
      await imagePath.writeAsBytes(image);

      // 4. Share
      await Share.shareXFiles(
        [XFile(imagePath.path)],
        text: message ?? 'I just won a match in Smart Words!',
      );
    } catch (e) {
      print('❌ Error sharing victory: $e');
    }
  }

  static Widget _buildScoreRow(String name, int score, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          name.toUpperCase(),
          style: GoogleFonts.cairo(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        Text(
          '$score',
          style: GoogleFonts.blackOpsOne(fontSize: 32, color: color),
        ),
      ],
    );
  }
}
