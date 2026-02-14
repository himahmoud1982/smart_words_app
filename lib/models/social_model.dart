import 'package:flutter/material.dart';

/// Social sharing platforms
enum SocialPlatform {
  whatsapp,
  facebook,
  twitter,
  instagram,
  telegram,
  snapchat,
}

/// Share content types
enum ShareContentType {
  achievement,
  levelComplete,
  highScore,
  challenge,
  invitation,
}

/// Share content model
class ShareContent {
  final String id;
  final ShareContentType type;
  final String title;
  final String titleAr;
  final String message;
  final String messageAr;
  final String? imageUrl;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;

  ShareContent({
    required this.id,
    required this.type,
    required this.title,
    required this.titleAr,
    required this.message,
    required this.messageAr,
    this.imageUrl,
    this.metadata = const {},
    required this.createdAt,
  });

  /// Get share text for platform
  String getShareText(SocialPlatform platform, bool isArabic) {
    final title = isArabic ? titleAr : title;
    final message = isArabic ? messageAr : message;

    switch (platform) {
      case SocialPlatform.twitter:
        return '$title\n$message\n#SmartWords #WordGame';
      case SocialPlatform.instagram:
        return '$title\n$message\n\n🎮 Smart Words Game';
      case SocialPlatform.whatsapp:
        return '$title\n\n$message\n\n🎮 شارك اللعبة مع أصدقائك!';
      case SocialPlatform.facebook:
        return '$title\n\n$message\n\n🎮 Smart Words - لعبة الكلمات الذكية';
      case SocialPlatform.telegram:
        return '$title\n\n$message\n\n🎮 Smart Words Game';
      case SocialPlatform.snapchat:
        return '$title\n$message';
    }
  }

  /// Get platform-specific URL
  String getPlatformUrl(SocialPlatform platform, String content) {
    final encodedContent = Uri.encodeComponent(content);

    switch (platform) {
      case SocialPlatform.whatsapp:
        return 'https://wa.me/?text=$encodedContent';
      case SocialPlatform.facebook:
        return 'https://www.facebook.com/sharer/sharer.php?u=$encodedContent';
      case SocialPlatform.twitter:
        return 'https://twitter.com/intent/tweet?text=$encodedContent';
      case SocialPlatform.instagram:
        // Instagram doesn't support direct sharing via URL
        return '';
      case SocialPlatform.telegram:
        return 'https://t.me/share/url?url=$encodedContent';
      case SocialPlatform.snapchat:
        // Snapchat doesn't support direct sharing via URL
        return '';
    }
  }

  ShareContent copyWith({
    String? id,
    ShareContentType? type,
    String? title,
    String? titleAr,
    String? message,
    String? messageAr,
    String? imageUrl,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
  }) {
    return ShareContent(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      titleAr: titleAr ?? this.titleAr,
      message: message ?? this.message,
      messageAr: messageAr ?? this.messageAr,
      imageUrl: imageUrl ?? this.imageUrl,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Social share template
class ShareTemplate {
  final String id;
  final ShareContentType type;
  final String name;
  final String nameAr;
  final String template;
  final String templateAr;
  final String? backgroundImagePath;
  final List<String> placeholders;

  ShareTemplate({
    required this.id,
    required this.type,
    required this.name,
    required this.nameAr,
    required this.template,
    required this.templateAr,
    this.backgroundImagePath,
    this.placeholders = const [],
  });

  /// Generate content from template
  ShareContent generateContent(Map<String, dynamic> values) {
    final message = _fillTemplate(template, values);
    final messageAr = _fillTemplate(templateAr, values);

    return ShareContent(
      id: '${id}_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      title: values['title'] ?? name,
      titleAr: values['titleAr'] ?? nameAr,
      message: message,
      messageAr: messageAr,
      metadata: values,
      createdAt: DateTime.now(),
    );
  }

  String _fillTemplate(String template, Map<String, dynamic> values) {
    String result = template;
    values.forEach((key, value) {
      result = result.replaceAll('{$key}', value.toString());
    });
    return result;
  }
}

/// Social stats model
class SocialStats {
  final int totalShares;
  final int totalInvites;
  final int friendsInvited;
  final int sharesByPlatform;
  final DateTime lastShareDate;

  SocialStats({
    required this.totalShares,
    required this.totalInvites,
    required this.friendsInvited,
    required this.sharesByPlatform,
    required this.lastShareDate,
  });

  SocialStats copyWith({
    int? totalShares,
    int? totalInvites,
    int? friendsInvited,
    int? sharesByPlatform,
    DateTime? lastShareDate,
  }) {
    return SocialStats(
      totalShares: totalShares ?? this.totalShares,
      totalInvites: totalInvites ?? this.totalInvites,
      friendsInvited: friendsInvited ?? this.friendsInvited,
      sharesByPlatform: sharesByPlatform ?? this.sharesByPlatform,
      lastShareDate: lastShareDate ?? this.lastShareDate,
    );
  }
}

/// Invitation reward model
class InvitationReward {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final String descriptionAr;
  final int coinsReward;
  final int xpReward;
  final String? itemRewardId;
  final int requiredInvites;

  InvitationReward({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.description,
    required this.descriptionAr,
    required this.coinsReward,
    required this.xpReward,
    this.itemRewardId,
    required this.requiredInvites,
  });

  /// Check if reward is claimed
  bool isClaimed(int currentInvites) {
    return currentInvites >= requiredInvites;
  }
}
