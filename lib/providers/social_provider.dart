import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:smart_words/models/social_model.dart';
import 'package:smart_words/models/user_model.dart';
import 'package:smart_words/providers/user_provider.dart';

/// Provider for social sharing functionality
class SocialProvider extends ChangeNotifier {
  final UserProvider _userProvider;

  List<ShareTemplate> _templates = [];
  List<InvitationReward> _invitationRewards = [];
  SocialStats _stats = SocialStats(
    totalShares: 0,
    totalInvites: 0,
    friendsInvited: 0,
    sharesByPlatform: 0,
    lastShareDate: DateTime.now(),
  );
  bool _isLoading = false;
  String? _errorMessage;

  SocialProvider(this._userProvider) {
    _initializeSocial();
  }

  // Getters
  List<ShareTemplate> get templates => _templates;
  List<InvitationReward> get invitationRewards => _invitationRewards;
  SocialStats get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Initialize social sharing
  Future<void> _initializeSocial() async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _templates = _getDefaultTemplates();
      _invitationRewards = _getDefaultInvitationRewards();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get default share templates
  List<ShareTemplate> _getDefaultTemplates() {
    return [
      // Achievement templates
      ShareTemplate(
        id: 'achievement_unlocked',
        type: ShareContentType.achievement,
        name: 'Achievement Unlocked',
        nameAr: 'إنجاز جديد',
        template: '🏆 I just unlocked the {achievementName} achievement in Smart Words!',
        templateAr: '🏆 لقد فتحت إنجاز {achievementName} في لعبة الكلمات الذكية!',
        placeholders: ['achievementName'],
      ),
      ShareTemplate(
        id: 'achievement_master',
        type: ShareContentType.achievement,
        name: 'Achievement Master',
        nameAr: 'سيد الإنجازات',
        template: '🌟 I\'m now an Achievement Master with {totalAchievements} achievements!',
        templateAr: '🌟 أنا الآن سيد الإنجازات مع {totalAchievements} إنجاز!',
        placeholders: ['totalAchievements'],
      ),

      // Level complete templates
      ShareTemplate(
        id: 'level_complete',
        type: ShareContentType.levelComplete,
        name: 'Level Complete',
        nameAr: 'إكمال المستوى',
        template: '🎉 I just completed Level {levelNumber} with {stars} stars!',
        templateAr: '🎉 لقد أكملت المستوى {levelNumber} بـ {stars} نجوم!',
        placeholders: ['levelNumber', 'stars'],
      ),
      ShareTemplate(
        id: 'level_perfect',
        type: ShareContentType.levelComplete,
        name: 'Perfect Level',
        nameAr: 'مستوى مثالي',
        template: '💯 Perfect! I completed Level {levelNumber} with 3 stars in {time} seconds!',
        templateAr: '💯 مثالي! أكملت المستوى {levelNumber} بـ 3 نجوم في {time} ثانية!',
        placeholders: ['levelNumber', 'time'],
      ),

      // High score templates
      ShareTemplate(
        id: 'high_score',
        type: ShareContentType.highScore,
        name: 'New High Score',
        nameAr: 'رقم قياسي جديد',
        template: '🚀 New High Score: {score} points! Can you beat me?',
        templateAr: '🚀 رقم قياسي جديد: {score} نقطة! هل يمكنك التغلب علي؟',
        placeholders: ['score'],
      ),
      ShareTemplate(
        id: 'daily_best',
        type: ShareContentType.highScore,
        name: 'Daily Best',
        nameAr: 'الأفضل اليوم',
        template: '⭐ I\'m the daily best with {score} points!',
        templateAr: '⭐ أنا الأفضل اليوم بـ {score} نقطة!',
        placeholders: ['score'],
      ),

      // Challenge templates
      ShareTemplate(
        id: 'challenge_friend',
        type: ShareContentType.challenge,
        name: 'Challenge Friend',
        nameAr: 'تحدي صديق',
        template: '🎮 I challenge you to beat my score of {score} in Smart Words!',
        templateAr: '🎮 أتحداك أن تتفوق على نتيجتي {score} في لعبة الكلمات الذكية!',
        placeholders: ['score'],
      ),
      ShareTemplate(
        id: 'challenge_level',
        type: ShareContentType.challenge,
        name: 'Challenge Level',
        nameAr: 'تحدي المستوى',
        template: '🎯 Can you complete Level {levelNumber} faster than my {time} seconds?',
        templateAr: '🎯 هل يمكنك إكمال المستوى {levelNumber} أسرع من {time} ثانية؟',
        placeholders: ['levelNumber', 'time'],
      ),

      // Invitation templates
      ShareTemplate(
        id: 'invite_friend',
        type: ShareContentType.invitation,
        name: 'Invite Friend',
        nameAr: 'دعوة صديق',
        template: '🎮 Join me in Smart Words! It\'s the best word game ever! 📱',
        templateAr: '🎮 انضم إلي في لعبة الكلمات الذكية! أفضل لعبة كلمات على الإطلاق! 📱',
        placeholders: [],
      ),
      ShareTemplate(
        id: 'invite_bonus',
        type: ShareContentType.invitation,
        name: 'Invite with Bonus',
        nameAr: 'دعوة مع مكافأة',
        template: '🎁 Get {bonusCoins} free coins when you join Smart Words using my invite!',
        templateAr: '🎁 احصل على {bonusCoins} عملة مجانية عند الانضمام للعبة الكلمات الذكية!',
        placeholders: ['bonusCoins'],
      ),
    ];
  }

  /// Get default invitation rewards
  List<InvitationReward> _getDefaultInvitationRewards() {
    return [
      InvitationReward(
        id: 'invite_1',
        name: 'First Friend',
        nameAr: 'أول صديق',
        description: 'Invite your first friend',
        descriptionAr: 'ادعُ صديقك الأول',
        coinsReward: 100,
        xpReward: 50,
        requiredInvites: 1,
      ),
      InvitationReward(
        id: 'invite_5',
        name: 'Social Butterfly',
        nameAr: 'الفراشة الاجتماعية',
        description: 'Invite 5 friends',
        descriptionAr: 'ادعُ 5 أصدقاء',
        coinsReward: 500,
        xpReward: 250,
        requiredInvites: 5,
      ),
      InvitationReward(
        id: 'invite_10',
        name: 'Network Builder',
        nameAr: 'باني الشبكة',
        description: 'Invite 10 friends',
        descriptionAr: 'ادعُ 10 أصدقاء',
        coinsReward: 1200,
        xpReward: 600,
        requiredInvites: 10,
      ),
      InvitationReward(
        id: 'invite_25',
        name: 'Influencer',
        nameAr: 'المؤثر',
        description: 'Invite 25 friends',
        descriptionAr: 'ادعُ 25 صديق',
        coinsReward: 3500,
        xpReward: 1500,
        requiredInvites: 25,
      ),
      InvitationReward(
        id: 'invite_50',
        name: 'Legend',
        nameAr: 'الأسطورة',
        description: 'Invite 50 friends',
        descriptionAr: 'ادعُ 50 صديق',
        coinsReward: 10000,
        xpReward: 5000,
        requiredInvites: 50,
      ),
    ];
  }

  /// Generate share content from template
  ShareContent generateContent(String templateId, Map<String, dynamic> values) {
    final template = _templates.firstWhere(
      (t) => t.id == templateId,
      orElse: () => _templates.first,
    );
    return template.generateContent(values);
  }

  /// Share content to platform
  Future<bool> shareContent(
    ShareContent content,
    SocialPlatform platform,
  ) async {
    try {
      final isArabic = _userProvider.user.language == 'ar';
      final shareText = content.getShareText(platform, isArabic);

      switch (platform) {
        case SocialPlatform.whatsapp:
        case SocialPlatform.facebook:
        case SocialPlatform.twitter:
        case SocialPlatform.telegram:
          final url = content.getPlatformUrl(platform, shareText);
          if (url.isNotEmpty) {
            // In a real app, you would use url_launcher here
            // For now, we'll use the share_plus package
            await Share.share(shareText, subject: content.title);
          } else {
            await Share.share(shareText, subject: content.title);
          }
          break;

        case SocialPlatform.instagram:
        case SocialPlatform.snapchat:
          // These platforms require native sharing
          await Share.share(shareText, subject: content.title);
          break;
      }

      // Update stats
      _stats = _stats.copyWith(
        totalShares: _stats.totalShares + 1,
        lastShareDate: DateTime.now(),
      );

      // Award coins for sharing (first 5 shares per day)
      if (_stats.totalShares <= 5) {
        await _userProvider.updateCoins(10);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Share image
  Future<bool> shareImage(String imagePath, String message) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await Share.shareXFiles(
          [XFile(imagePath)],
          text: message,
        );

        // Update stats
        _stats = _stats.copyWith(
          totalShares: _stats.totalShares + 1,
          lastShareDate: DateTime.now(),
        );

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Generate share image (simplified version)
  Future<String?> generateShareImage(
    ShareContent content,
  ) async {
    try {
      // In a real app, you would use a package like 'screenshot' or 'flutter_image_compress'
      // For now, we'll return a placeholder path
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/share_${DateTime.now().millisecondsSinceEpoch}.png';

      // Create a simple placeholder image
      // In production, you would render the content to an image
      return path;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Invite friend
  Future<bool> inviteFriend(SocialPlatform platform) async {
    try {
      final content = generateContent('invite_friend', {
        'bonusCoins': 100,
      });

      final success = await shareContent(content, platform);

      if (success) {
        _stats = _stats.copyWith(
          totalInvites: _stats.totalInvites + 1,
        );

        // Award coins for inviting
        await _userProvider.updateCoins(50);

        notifyListeners();
      }

      return success;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Claim invitation reward
  Future<bool> claimInvitationReward(String rewardId) async {
    try {
      final reward = _invitationRewards.firstWhere(
        (r) => r.id == rewardId,
      );

      if (_stats.friendsInvited >= reward.requiredInvites) {
        // Award rewards
        await _userProvider.updateCoins(reward.coinsReward);
        await _userProvider.addXP(reward.xpReward);

        notifyListeners();
        return true;
      }

      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Get claimable rewards
  List<InvitationReward> get claimableRewards {
    return _invitationRewards
        .where((reward) => reward.isClaimed(_stats.friendsInvited))
        .toList();
  }

  /// Get pending rewards
  List<InvitationReward> get pendingRewards {
    return _invitationRewards
        .where((reward) => !reward.isClaimed(_stats.friendsInvited))
        .toList();
  }

  /// Copy invite link to clipboard
  Future<bool> copyInviteLink() async {
    try {
      final inviteLink = 'https://smartwords.game/invite?ref=${_userProvider.user.id}';
      await Clipboard.setData(ClipboardData(text: inviteLink));
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Refresh social data
  Future<void> refresh() async {
    await _initializeSocial();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
