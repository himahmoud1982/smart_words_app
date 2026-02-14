import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'user_provider.dart';

class ArenaProvider extends ChangeNotifier {
  UserProvider userProvider;

  ArenaProvider(this.userProvider);

  void updateUserProvider(UserProvider newUser) {
    userProvider = newUser;
    notifyListeners();
  }

  ArenaState? get currentRun => userProvider.progress?.currentArenaRun;
  bool get isInRun => currentRun?.isActive ?? false;

  /// Start a new run
  Future<bool> startRun({bool useTicket = false}) async {
    return await userProvider.startArenaRun(useTicket: useTicket);
  }

  /// Record a win
  Future<void> recordWin() async {
    await userProvider.recordArenaWin();
    notifyListeners();
  }

  /// Record a loss
  Future<void> recordLoss() async {
    await userProvider.recordArenaLoss();
    notifyListeners();
  }

  /// Get status text (Arabic)
  String getStatusText() {
    if (!isInRun) return "لا توجد بطولة نشطة";
    return "الانجاز الحالي: ${currentRun!.currentWins} فوز / ${currentRun!.currentLosses} خسارة";
  }

  /// End run manually (only if failed or completed)
  Future<void> endRun() async {
    if (currentRun == null) return;
    await userProvider.endArenaRun(isCompleted: currentRun!.currentWins >= 5);
    notifyListeners();
  }
}
