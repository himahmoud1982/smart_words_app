import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:ui' as ui;
import '../../providers/user_provider.dart';

class VictoryVaultDialog extends StatefulWidget {
  final double progress;
  final bool isReady;
  final VoidCallback onOpen;

  const VictoryVaultDialog({
    super.key,
    required this.progress,
    required this.isReady,
    required this.onOpen,
  });

  @override
  State<VictoryVaultDialog> createState() => _VictoryVaultDialogState();
}

class _VictoryVaultDialogState extends State<VictoryVaultDialog> {
  bool _isOpening = false;

  @override
  Widget build(BuildContext context) {
    final progress = widget.progress;
    final isReady = widget.isReady;

    return BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white24),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 5,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'صندوق الانتصار',
                style: GoogleFonts.cairo(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              
              // 📦 Vault Icon with Animation
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
                child: Center(
                  child: _isOpening
                      ? const CircularProgressIndicator(color: Colors.amber)
                      : Icon(
                          isReady ? Icons.lock_open_rounded : Icons.lock_rounded,
                          size: 80,
                          color: isReady ? Colors.amber : Colors.white24,
                        ).animate(
                          onPlay: (c) => c.repeat(reverse: true),
                        ).scale(
                          begin: const Offset(1, 1),
                          end: const Offset(1.1, 1.1),
                          duration: 1.seconds,
                        ),
                ),
              ).animate().shimmer(duration: 2.seconds, color: Colors.amber.withOpacity(0.3)),
              
              const SizedBox(height: 30),
              
              // 📊 Progress Bar
              Stack(
                children: [
                  Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.amber, Colors.orange],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.5),
                            blurRadius: 10,
                          )
                        ],
                      ),
                    ).animate().shimmer(duration: 1.seconds),
                  ),
                ],
              ),
              
              const SizedBox(height: 10),
              
              Text(
                'التقدم: ${(progress * 100).toInt()}%',
                style: GoogleFonts.cairo(color: Colors.white70, fontWeight: FontWeight.bold),
              ),
              
              const SizedBox(height: 30),
              
              // 🔘 Action Button
              ElevatedButton(
                onPressed: isReady && !_isOpening ? () => _handleOpenVault(context) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isReady ? Colors.amber : Colors.white10,
                  foregroundColor: Colors.black87,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                ),
                child: _isOpening
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        isReady ? 'فتح الصندوق الآن!' : 'استمر في الفوز لفتحه',
                        style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
                      ),
              ).animate(target: isReady ? 1 : 0)
               .shake(duration: 500.ms),
            ],
          ),
        ).animate().scale(curve: Curves.elasticOut, duration: 600.ms),
      ),
    );
  }

  Future<void> _handleOpenVault(BuildContext context) async {
    setState(() => _isOpening = true);

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final result = await userProvider.unlockVictoryVault(
        productId: 'victory_vault_unlock',
        amountUsd: 0.99,
      );

      if (mounted) {
        setState(() => _isOpening = false);

        if (result['success'] == true) {
          // Show success dialog
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
              title: Text(
                '🎉 تم فتح الصندوق!',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
              content: Text(
                'حصلت على ${result['diamonds']} ماسة!',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close success dialog
                    Navigator.of(context).pop(); // Close vault dialog
                  },
                  child: Text(
                    'رائع!',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        } else {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['error'] ?? 'فشل فتح الصندوق',
                style: GoogleFonts.cairo(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isOpening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'حدث خطأ: $e',
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
