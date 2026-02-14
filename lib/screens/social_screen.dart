import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:smart_words/models/social_model.dart';
import 'package:smart_words/providers/social_provider.dart';
import 'package:smart_words/providers/user_provider.dart';
import 'package:smart_words/widgets/modern_widgets.dart';

/// Main social sharing screen
class SocialScreen extends StatefulWidget {
  const SocialScreen({super.key});

  @override
  State<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends State<SocialScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.pink.shade900,
              Colors.purple.shade900,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildTabs(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildShareTab(),
                    _buildInviteTab(),
                    _buildRewardsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return GlassCard(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(width: 16),

          // Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'المشاركة الاجتماعية',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'شارك إنجازاتك مع الأصدقاء',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),

          // Stats
          Consumer<SocialProvider>(
            builder: (context, provider, child) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.amber.withOpacity(0.5),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.share,
                      color: Colors.amber,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${provider.stats.totalShares}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    ).animate().fadeIn().slideY();
  }

  Widget _buildTabs() {
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: TabBar(
        controller: _tabController,
        indicatorColor: Colors.amber,
        labelColor: Colors.amber,
        unselectedLabelColor: Colors.white.withOpacity(0.5),
        tabs: const [
          Tab(
            icon: Icon(Icons.share),
            text: 'مشاركة',
          ),
          Tab(
            icon: Icon(Icons.person_add),
            text: 'دعوة',
          ),
          Tab(
            icon: Icon(Icons.card_giftcard),
            text: 'مكافآت',
          ),
        ],
      ),
    );
  }

  Widget _buildShareTab() {
    return Consumer<SocialProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.amber),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Quick share section
            _buildQuickShareSection(provider),

            const SizedBox(height: 24),

            // Share templates
            const Text(
              'قوالب المشاركة',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            ...provider.templates.map((template) {
              return ShareTemplateCard(
                template: template,
                onTap: () => _showShareOptions(template),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildQuickShareSection(SocialProvider provider) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'مشاركة سريعة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          // Platform buttons
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: SocialPlatform.values.map((platform) {
              return _buildPlatformButton(platform, provider);
            }).toList(),
          ),
        ],
      ),
    ).animate().fadeIn().slideY();
  }

  Widget _buildPlatformButton(SocialPlatform platform, SocialProvider provider) {
    return GestureDetector(
      onTap: () => _quickShare(platform, provider),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: _getPlatformColor(platform).withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _getPlatformColor(platform).withOpacity(0.5),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getPlatformIcon(platform),
              color: _getPlatformColor(platform),
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              _getPlatformNameAr(platform),
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInviteTab() {
    return Consumer<SocialProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.amber),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Invite banner
            _buildInviteBanner(provider),

            const SizedBox(height: 24),

            // Invite link section
            _buildInviteLinkSection(provider),

            const SizedBox(height: 24),

            // Platform invite buttons
            const Text(
              'ادعُ عبر',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: SocialPlatform.values.map((platform) {
                return _buildInvitePlatformButton(platform, provider);
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInviteBanner(SocialProvider provider) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.card_giftcard,
              color: Colors.amber,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ادعُ أصدقاءك',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'احصل على 50 عملة لكل دعوة',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY();
  }

  Widget _buildInviteLinkSection(SocialProvider provider) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'رابط الدعوة',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'https://smartwords.game/invite?ref=${provider.stats.totalInvites}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.7),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () async {
                    final success = await provider.copyInviteLink();
                    if (success && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم نسخ الرابط!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy, color: Colors.amber),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvitePlatformButton(SocialPlatform platform, SocialProvider provider) {
    return GestureDetector(
      onTap: () async {
        final success = await provider.inviteFriend(platform);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تمت الدعوة عبر ${_getPlatformNameAr(platform)}!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      },
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: _getPlatformColor(platform).withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _getPlatformColor(platform).withOpacity(0.5),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getPlatformIcon(platform),
              color: _getPlatformColor(platform),
              size: 32,
            ),
            const SizedBox(height: 4),
            Text(
              _getPlatformNameAr(platform),
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardsTab() {
    return Consumer<SocialProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.amber),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Stats section
            _buildStatsSection(provider),

            const SizedBox(height: 24),

            // Rewards list
            const Text(
              'مكافآت الدعوة',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            ...provider.invitationRewards.map((reward) {
              return InvitationRewardCard(
                reward: reward,
                currentInvites: provider.stats.friendsInvited,
                onTap: () => _claimReward(reward, provider),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildStatsSection(SocialProvider provider) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                'المشاركات',
                '${provider.stats.totalShares}',
                Icons.share,
                Colors.blue,
              ),
              _buildStatItem(
                'الدعوات',
                '${provider.stats.totalInvites}',
                Icons.person_add,
                Colors.green,
              ),
              _buildStatItem(
                'الأصدقاء',
                '${provider.stats.friendsInvited}',
                Icons.people,
                Colors.purple,
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideY();
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  void _quickShare(SocialPlatform platform, SocialProvider provider) {
    final content = provider.generateContent('high_score', {
      'score': provider.stats.totalShares * 100,
    });
    provider.shareContent(content, platform);
  }

  void _showShareOptions(ShareTemplate template) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _ShareOptionsSheet(template: template),
    );
  }

  void _claimReward(InvitationReward reward, SocialProvider provider) async {
    final success = await provider.claimInvitationReward(reward.id);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم استلام ${reward.nameAr}!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}

/// Share template card widget
class ShareTemplateCard extends StatelessWidget {
  final ShareTemplate template;
  final VoidCallback onTap;

  const ShareTemplateCard({
    super.key,
    required this.template,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: _getTypeColor(template.type).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getTypeIcon(template.type),
                color: _getTypeColor(template.type),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    template.nameAr,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    template.templateAr,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.7),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withOpacity(0.5),
            ),
          ],
        ),
      ).animate().fadeIn().slideX(),
    );
  }

  Color _getTypeColor(ShareContentType type) {
    switch (type) {
      case ShareContentType.achievement:
        return Colors.amber;
      case ShareContentType.levelComplete:
        return Colors.green;
      case ShareContentType.highScore:
        return Colors.blue;
      case ShareContentType.challenge:
        return Colors.red;
      case ShareContentType.invitation:
        return Colors.purple;
    }
  }

  IconData _getTypeIcon(ShareContentType type) {
    switch (type) {
      case ShareContentType.achievement:
        return Icons.emoji_events;
      case ShareContentType.levelComplete:
        return Icons.check_circle;
      case ShareContentType.highScore:
        return Icons.star;
      case ShareContentType.challenge:
        return Icons.sports_score;
      case ShareContentType.invitation:
        return Icons.person_add;
    }
  }
}

/// Share options bottom sheet
class _ShareOptionsSheet extends StatelessWidget {
  final ShareTemplate template;

  const _ShareOptionsSheet({required this.template});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SocialProvider>();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.pink.shade900,
            Colors.purple.shade900,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Template info
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(
                  _getTypeIcon(template.type),
                  color: _getTypeColor(template.type),
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  template.nameAr,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  template.templateAr,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Platform buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: SocialPlatform.values.map((platform) {
                return _buildPlatformButton(platform, provider, template);
              }).toList(),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildPlatformButton(
    SocialPlatform platform,
    SocialProvider provider,
    ShareTemplate template,
  ) {
    return GestureDetector(
      onTap: () async {
        final content = provider.generateContent(template.id, {
          'score': 1000,
          'levelNumber': 5,
          'stars': 3,
          'time': 30,
          'achievementName': 'البطل',
          'totalAchievements': 10,
          'bonusCoins': 100,
        });

        final success = await provider.shareContent(content, platform);
        if (success && mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تمت المشاركة عبر ${_getPlatformNameAr(platform)}!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      },
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: _getPlatformColor(platform).withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _getPlatformColor(platform).withOpacity(0.5),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getPlatformIcon(platform),
              color: _getPlatformColor(platform),
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              _getPlatformNameAr(platform),
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(ShareContentType type) {
    switch (type) {
      case ShareContentType.achievement:
        return Colors.amber;
      case ShareContentType.levelComplete:
        return Colors.green;
      case ShareContentType.highScore:
        return Colors.blue;
      case ShareContentType.challenge:
        return Colors.red;
      case ShareContentType.invitation:
        return Colors.purple;
    }
  }

  IconData _getTypeIcon(ShareContentType type) {
    switch (type) {
      case ShareContentType.achievement:
        return Icons.emoji_events;
      case ShareContentType.levelComplete:
        return Icons.check_circle;
      case ShareContentType.highScore:
        return Icons.star;
      case ShareContentType.challenge:
        return Icons.sports_score;
      case ShareContentType.invitation:
        return Icons.person_add;
    }
  }
}

/// Invitation reward card widget
class InvitationRewardCard extends StatelessWidget {
  final InvitationReward reward;
  final int currentInvites;
  final VoidCallback onTap;

  const InvitationRewardCard({
    super.key,
    required this.reward,
    required this.currentInvites,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isClaimed = currentInvites >= reward.requiredInvites;
    final progress = (currentInvites / reward.requiredInvites).clamp(0.0, 1.0);

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Reward icon
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isClaimed
                  ? Colors.green.withOpacity(0.3)
                  : Colors.amber.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isClaimed ? Colors.green : Colors.amber,
                width: 2,
              ),
            ),
            child: Icon(
              isClaimed ? Icons.check_circle : Icons.lock,
              color: isClaimed ? Colors.green : Colors.amber,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),

          // Reward info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reward.nameAr,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  reward.descriptionAr,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 8),

                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isClaimed ? Colors.green : Colors.amber,
                    ),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$currentInvites / ${reward.requiredInvites} صديق',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),

          // Rewards
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (reward.coinsReward > 0)
                Row(
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: Colors.amber,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${reward.coinsReward}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                  ],
                ),
              if (reward.xpReward > 0)
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: Colors.blue,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${reward.xpReward} XP',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: Bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideX();
  }
}

// Helper functions
Color _getPlatformColor(SocialPlatform platform) {
  switch (platform) {
    case SocialPlatform.whatsapp:
      return Colors.green;
    case SocialPlatform.facebook:
      return Colors.blue;
    case SocialPlatform.twitter:
      return Colors.lightBlue;
    case SocialPlatform.instagram:
      return Colors.pink;
    case SocialPlatform.telegram:
      return Colors.blue.shade700;
    case SocialPlatform.snapchat:
      return Colors.yellow;
  }
}

IconData _getPlatformIcon(SocialPlatform platform) {
  switch (platform) {
    case SocialPlatform.whatsapp:
      return Icons.message;
    case SocialPlatform.facebook:
      return Icons.facebook;
    case SocialPlatform.twitter:
      return Icons.flutter_dash;
    case SocialPlatform.instagram:
      return Icons.camera_alt;
    case SocialPlatform.telegram:
      return Icons.send;
    case SocialPlatform.snapchat:
      return Icons.photo_camera;
  }
}

String _getPlatformNameAr(SocialPlatform platform) {
  switch (platform) {
    case SocialPlatform.whatsapp:
      return 'واتساب';
    case SocialPlatform.facebook:
      return 'فيسبوك';
    case SocialPlatform.twitter:
      return 'تويتر';
    case SocialPlatform.instagram:
      return 'إنستغرام';
    case SocialPlatform.telegram:
      return 'تيليجرام';
    case SocialPlatform.snapchat:
      return 'سناب شات';
  }
}
