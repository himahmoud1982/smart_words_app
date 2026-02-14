// lib/screens/leaderboards_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/user_provider.dart';

// ═══════════════════════════════════════════════════════════════
// 🏆 LEADERBOARDS SCREEN
// ═══════════════════════════════════════════════════════════════

class LeaderboardsScreen extends StatelessWidget {
  const LeaderboardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final isRTL = languageProvider.isRTL;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(languageProvider.t('leaderboard')),
          centerTitle: true,
          leading: IconButton(
            icon: Icon(isRTL ? Icons.arrow_forward : Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.leaderboard, size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                languageProvider.isRTL ? 'قريباً...' : 'Coming Soon...',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                languageProvider.isRTL
                    ? 'سيتم إضافة لوحة المتصدرين قريباً'
                    : 'Leaderboards feature coming soon',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}