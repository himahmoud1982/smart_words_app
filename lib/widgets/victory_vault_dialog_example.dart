import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../l10n/app_localizations.dart';

/// Example implementation of VictoryVaultDialog
/// This shows how to integrate with the new UserProvider monetization methods
class VictoryVaultDialog extends StatelessWidget {
  const VictoryVaultDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final progress = userProvider.progress?.victoryVaultProgress ?? 0.0;
    final isVaultReady = progress >= 1.0;
    final l10n = AppLocalizations.of(context)!;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.1),
              Theme.of(context).colorScheme.secondary.withOpacity(0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 🏆 Vault Icon
            Icon(
              Icons.lock_open,
              size: 64,
              color: isVaultReady
                  ? Colors.amber
                  : Colors.grey,
            ),

            const SizedBox(height: 16),

            // Title
            Text(
              l10n.victoryVaultTitle,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // Description
            Text(
              isVaultReady
                  ? l10n.vaultReadyDescription
                  : l10n.vaultProgressDescription,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),

            const SizedBox(height: 24),

            // Progress Bar
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                isVaultReady
                    ? Colors.amber
                    : Theme.of(context).colorScheme.primary,
              ),
              minHeight: 8,
            ),

            const SizedBox(height: 8),

            // Progress Text
            Text(
              '${(progress * 100).toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isVaultReady
                    ? Colors.amber
                    : Theme.of(context).colorScheme.primary,
              ),
            ),

            const SizedBox(height: 24),

            // Action Buttons
            if (isVaultReady) ...[
              // Open Button - Calls unlockVictoryVault
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _handleOpenVault(context, userProvider),
                  icon: const Icon(Icons.diamond),
                  label: Text(l10n.openVaultButton),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                  ),
                ),
              ),
            ] else ...[
              // Close Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.closeButton),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Handle opening the vault
  /// This method demonstrates how to call the new unlockVictoryVault method
  Future<void> _handleOpenVault(BuildContext context, UserProvider userProvider) async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    // Call the unlockVictoryVault method
    // TODO: Replace with actual IAP product ID and price
    final result = await userProvider.unlockVictoryVault(
      productId: 'victory_vault_unlock',
      amountUsd: 0.99, // Price in USD
    );

    // Close loading dialog
    if (context.mounted) {
      Navigator.of(context).pop();
    }

    // Handle result
    if (result['success'] == true) {
      // Show success dialog
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
            title: const Text('🎉 Vault Opened!'),
            content: Text(
              'You received ${result['diamonds']} Diamonds!',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Awesome!'),
              ),
            ],
          ),
        );
      }

      // Close the vault dialog
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    } else {
      // Show error dialog
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['error'] ?? 'Failed to open vault'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

/// Example: How to call checkVictoryVault after level completion
/// This should be called in your level completion screen
class LevelCompletionScreen extends StatelessWidget {
  final int levelNumber;
  final int score;

  const LevelCompletionScreen({
    super.key,
    required this.levelNumber,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Level $levelNumber Completed!'),
            Text('Score: $score'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _handleContinue(context),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleContinue(BuildContext context) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    // Call checkVictoryVault to increment progress
    await userProvider.checkVictoryVault(score);

    // Navigate to next screen
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }
}

/// Example: How to integrate Starter Pack in your UI
class StarterPackBanner extends StatelessWidget {
  const StarterPackBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final isAvailable = userProvider.isStarterPackAvailable;

    if (!isAvailable) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.withOpacity(0.8),
            Colors.pink.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.card_giftcard, color: Colors.white, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🎁 Starter Pack!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '1000 Coins + 50 Diamonds + 5 Tickets',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _handlePurchase(context, userProvider),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.purple,
            ),
            child: const Text('Buy \$0.99'),
          ),
        ],
      ),
    );
  }

  Future<void> _handlePurchase(BuildContext context, UserProvider userProvider) async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    // Call the purchaseStarterPack method
    // TODO: Replace with actual IAP product ID and price
    final result = await userProvider.purchaseStarterPack(
      productId: 'starter_pack',
      amountUsd: 0.99,
    );

    // Close loading dialog
    if (context.mounted) {
      Navigator.of(context).pop();
    }

    // Handle result
    if (result['success'] == true) {
      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '🎉 Starter Pack purchased! +${result['coins']} Coins, +${result['diamonds']} Diamonds, +${result['arenaTickets']} Tickets',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      // Show error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['error'] ?? 'Failed to purchase starter pack'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

/// Extension methods for AppLocalizations
/// Add these to your l10n files
extension AppLocalizationsExtension on AppLocalizations {
  String get victoryVaultTitle => 'Victory Vault';
  String get vaultReadyDescription => 'Your vault is full! Open it to claim 500 Diamonds!';
  String get vaultProgressDescription => 'Win levels to fill your vault and unlock rewards!';
  String get openVaultButton => 'Open Vault (\$0.99)';
  String get closeButton => 'Close';
}
