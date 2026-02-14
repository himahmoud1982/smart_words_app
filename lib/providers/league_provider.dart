import 'package:flutter/material.dart';
import 'dart:math';

class LeagueUser {
  final String id;
  final String name;
  final int score;
  final String rank; // Bronze, Silver, Gold
  final bool isBot;

  LeagueUser({
    required this.id,
    required this.name,
    required this.score,
    required this.rank,
    this.isBot = false,
  });
}

class LeagueProvider with ChangeNotifier {
  List<LeagueUser> _currentLeagueUsers = [];
  String _userRank = 'Bronze';
  bool _isLoading = false;

  List<LeagueUser> get currentLeagueUsers => _currentLeagueUsers;
  String get userRank => _userRank;
  bool get isLoading => _isLoading;

  Future<void> loadLeague(int userScore, String username) async {
    _isLoading = true;
    notifyListeners();

    // Determine rank based on score (simplified)
    if (userScore > 5000) _userRank = 'Gold';
    else if (userScore > 2000) _userRank = 'Silver';
    else _userRank = 'Bronze';

    // Generate simulated bot data mixed with real user
    _currentLeagueUsers = _generateSimulatedLeague(userScore, username, _userRank);
    
    // Sort by score
    _currentLeagueUsers.sort((a, b) => b.score.compareTo(a.score));

    await Future.delayed(const Duration(seconds: 1)); // Simulate network
    _isLoading = false;
    notifyListeners();
  }

  List<LeagueUser> _generateSimulatedLeague(int userScore, String username, String rank) {
    final List<LeagueUser> users = [];
    final random = Random();
    
    // Add real user
    users.add(LeagueUser(id: 'me', name: username, score: userScore, rank: rank));

    // Common names for bots
    final botNames = [
      'Ahmad', 'Sarah', 'Laila', 'Zaid', 'Noor', 'Mona', 'Ali', 'Mariam',
      'WordMaster', 'PuzzleKing', 'Lexiq89', 'Smarty', 'SkyWalker', 'Shadow'
    ];

    // Determine score range based on rank
    int minScore = 0;
    int maxScore = 1000;
    if (rank == 'Silver') { minScore = 2001; maxScore = 5000; }
    else if (rank == 'Gold') { minScore = 5001; maxScore = 15000; }

    for (int i = 0; i < 14; i++) {
      final name = botNames[random.nextInt(botNames.length)];
      final score = minScore + random.nextInt(maxScore - minScore + 1);
      users.add(LeagueUser(
        id: 'bot_$i',
        name: name,
        score: score,
        rank: rank,
        isBot: true,
      ));
    }

    return users;
  }
}
