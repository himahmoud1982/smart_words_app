import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/haptic_service.dart';

class AchievementService {
  static const int milestoneFrequency = 5;

  /// Checks if a milestone has been reached but not claimed
  static bool isMilestoneLevel(int levelNumber) {
    return levelNumber > 0 && levelNumber % milestoneFrequency == 0;
  }

  /// Checks if a level is a "Secret Level" (e.g., ends in 7 or 3)
  static bool isSecretLevel(int levelNumber) {
    if (levelNumber == 0) return false;
    final lastDigit = levelNumber % 10;
    return lastDigit == 7 || lastDigit == 3;
  }

  /// Processes rewards for a level completion
  static Future<void> checkAndAwardMilestone(BuildContext context, int levelNumber) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final progress = userProvider.progress;

    if (progress == null) return;

    if (isMilestoneLevel(levelNumber) && !progress.claimedMilestones.contains(levelNumber)) {
      // Award Milestone
      print('🎁 Milestone Reached: Level $levelNumber');
      
      // Define rewards (e.g., 50 coins and 1 heart)
      await userProvider.addCoins(50);
      await userProvider.addHearts(1);
      
      // Update claimed milestones
      final newList = List<int>.from(progress.claimedMilestones)..add(levelNumber);
      await userProvider.updateClaimedMilestones(newList);

      HapticService.success();
      
      // Show reward dialog (localized in UI)
      _showRewardDialog(context, levelNumber);
    }
  }

  static void _showRewardDialog(BuildContext context, int levelNumber) {
    // This should usually be called from UI, but for automation we can trigger a notification or similar
    // For now, we'll assume the UI handles it based on provider changes or a callback
  }
}


