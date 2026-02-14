import 'package:firebase_database/firebase_database.dart';
import 'dart:async';

class RealtimeGameService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  DatabaseReference? _matchRef;
  String? _myPlayerId;

  /// Initialize listener for a specific match
  Future<void> initMatch(String matchId, String playerId) async {
    _matchRef = _db.ref('active_matches/$matchId');
    _myPlayerId = playerId;

    // 💡 ميزة احترافية: نظام التواجد (Presence)
    final statusRef = _matchRef!.child('status/$playerId');
    
    // 1. عندما يتصل، اكتب "online"
    await statusRef.set('online');
    
    // 2. أخبر السيرفر: "إذا انقطع اتصالي، حول حالتي لـ offline فوراً"
    await statusRef.onDisconnect().set('offline');
  }

  /// Sync player score
  Future<void> updateScore(int score) async {
    if (_matchRef == null || _myPlayerId == null) return;
    await _matchRef!.child('scores/$_myPlayerId').set(score);
  }

  /// Send an emote
  Future<void> sendEmote(String emoteId) async {
    if (_matchRef == null || _myPlayerId == null) return;
    await _matchRef!.child('emotes').set({
      'senderId': _myPlayerId,
      'emoteId': emoteId,
      'timestamp': ServerValue.timestamp,
    });
  }

  /// مراقبة حالة الخصم
  Stream<String> getOpponentStatusStream(String opponentId) {
     if (_matchRef == null) return const Stream.empty();
     return _matchRef!.child('status/$opponentId').onValue.map((event) {
       return event.snapshot.value?.toString() ?? 'offline';
     });
  }

  /// Get scores stream
  Stream<Map<String, int>> getScoresStream() {
    if (_matchRef == null) return const Stream.empty();
    return _matchRef!.child('scores').onValue.map((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return {};
      return data.map((key, value) => MapEntry(key.toString(), (value as num).toInt()));
    });
  }

  /// Get emotes stream
  Stream<Map<String, dynamic>> getEmotesStream() {
    if (_matchRef == null) return const Stream.empty();
    return _matchRef!.child('emotes').onValue.map((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return {};
      return Map<String, dynamic>.from(data);
    });
  }

  /// Clean up
  void disposeMatch() {
    if (_matchRef != null && _myPlayerId != null) {
      _matchRef!.child('status/$_myPlayerId').onDisconnect().cancel();
      _matchRef!.child('status/$_myPlayerId').set('offline');
    }
    _matchRef = null;
    _myPlayerId = null;
  }
}
