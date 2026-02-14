import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_service.dart';
import '../utils/constants.dart';

class SocialService {
  final FirebaseFirestore _firestore = FirebaseService().firestore;

  // ═══════════════════════════════════════════════════════════
  // 🎟️ REFERRAL SYSTEM
  // ═══════════════════════════════════════════════════════════

  /// Generate a unique referral code for a user
  String generateReferralCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();
    return List.generate(6, (index) => chars[random.nextInt(chars.length)]).join();
  }

  /// Claim a referral code
  Future<bool> claimReferral(String code, String currentUserId) async {
    try {
      // 1. Find user with this code
      final query = await _firestore
          .collection(FirebaseConstants.collectionUsers)
          .where('profile.referral_code', isEqualTo: code.toUpperCase())
          .limit(1)
          .get();

      if (query.docs.isEmpty) return false;

      final referrerId = query.docs.first.id;
      if (referrerId == currentUserId) return false;

      // 2. Update referrer (Add reward)
      await _firestore.collection(FirebaseConstants.collectionUsers).doc(referrerId).update({
        'currency.coins': FieldValue.increment(100),
        'profile.referrals_count': FieldValue.increment(1),
      });

      // 3. Update current user (Mark as referred)
      await _firestore.collection(FirebaseConstants.collectionUsers).doc(currentUserId).update({
        'profile.referred_by': referrerId,
        'currency.coins': FieldValue.increment(50),
      });

      return true;
    } catch (e) {
      print('❌ Referral Error: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // ⚔️ MULTIPLAYER MATCHMAKING
  // ═══════════════════════════════════════════════════════════

  /// Join matchmaking queue
  Future<void> joinQueue(String userId, String username, String? avatar, int eloRating) async {
    await _firestore.collection('matchmaking').doc(userId).set({
      'userId': userId,
      'username': username,
      'avatar': avatar,
      'eloRating': eloRating,
      'status': 'searching',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  /// Cancel matchmaking
  Future<void> cancelMatchmaking(String userId) async {
    await _firestore.collection('matchmaking').doc(userId).delete();
  }

  /// Listen for matches
  Stream<DocumentSnapshot> listenForMatch(String userId) {
    return _firestore.collection('matchmaking').doc(userId).snapshots();
  }

  /// Get real-time count of players currently in matchmaking
  Stream<int> getLivePlayersCount() {
    return _firestore
        .collection('matchmaking')
        .where('status', isEqualTo: 'searching')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Try to find a match with ELO filtering
  Future<Map<String, dynamic>?> findMatch(String userId, String username, String? avatar, int userElo) async {
    try {
      // 1. FIRST: Look for EXISTING players who are already searching
      final others = await _firestore
          .collection('matchmaking')
          .where('status', isEqualTo: 'searching')
          .get();

      final candidates = others.docs.where((doc) {
         if (doc.id == userId) return false;
         
         final data = doc.data();
         if (data['status'] != 'searching') return false;

         // Check if ELO is within range (Manual filter if index is missing, though index is better)
         final oppElo = data['eloRating'] as int? ?? 1000;
         if ((oppElo - userElo).abs() > 300) return false;

         // CHECK TIMEOUT: Filter out stale requests older than 45 seconds
         if (data['timestamp'] == null) return false;
         final ts = (data['timestamp'] as Timestamp).toDate();
         final diff = DateTime.now().difference(ts);
         
         return diff.inSeconds < 45; 
      }).toList();
      
      candidates.sort((a, b) {
        final ta = a.data()['timestamp'] as Timestamp?;
        final tb = b.data()['timestamp'] as Timestamp?;
        if (ta == null || tb == null) return 0;
        return tb.compareTo(ta);
      });

      // 2. If candidates exist, try to match IMMEDIATELY
      for (final opponent in candidates) {
        final opponentId = opponent.id;
        final matchId = '${userId}_${opponentId}_${DateTime.now().millisecondsSinceEpoch}';

        final result = await _firestore.runTransaction((transaction) async {
          final oppDoc = await transaction.get(_firestore.collection('matchmaking').doc(opponentId));

          if (!oppDoc.exists || oppDoc.get('status') != 'searching') return null;

          final oppData = oppDoc.data() as Map<String, dynamic>;

          // Add SELF as matched
          transaction.set(_firestore.collection('matchmaking').doc(userId), {
            'userId': userId,
            'username': username,
            'avatar': avatar,
            'eloRating': userElo,
            'status': 'matched',
            'matchId': matchId,
            'opponentId': opponentId,
            'opponentName': oppData['username'],
            'opponentAvatar': oppData['avatar'],
            'role': 'guest',
            'timestamp': FieldValue.serverTimestamp(),
          });

          // Update OPPONENT as matched
          transaction.update(_firestore.collection('matchmaking').doc(opponentId), {
            'status': 'matched',
            'matchId': matchId,
            'opponentId': userId,
            'opponentName': username,
            'opponentAvatar': avatar,
            'role': 'host',
          });

          // Create match
          transaction.set(_firestore.collection('matches').doc(matchId), {
            'players': [opponentId, userId],
            'playerNames': {opponentId: oppData['username'], userId: username},
            'status': 'starting',
            'createdAt': FieldValue.serverTimestamp(),
            'scores': {opponentId: 0, userId: 0},
          });

          return {
            'matchId': matchId,
            'opponentId': opponentId,
            'opponentName': oppData['username'],
            'opponentAvatar': oppData['avatar'],
          };
        });

        if (result != null) return result;
      }

      await joinQueue(userId, username, avatar, userElo);
      return null; 

    } catch (e) {
      print('❌ Matchmaking Error: $e');
      return null;
    }
  }
}
