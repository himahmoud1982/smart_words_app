import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:ui' as ui;
import '../../providers/user_provider.dart';

class StarterPackDialog extends StatefulWidget {
  const StarterPackDialog({super.key});

  @override
  State<StarterPackDialog> createState() => _StarterPackDialogState();
}

class _StarterPackDialogState extends State<StarterPackDialog> {
  bool _isPurchasing = false;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final isAvailable = userProvider.isStarterPackAvailable;

    if (!isAvailable) {
      return const SizedBox.shrink();
    }

    return BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6B21A8), Color(0xFFBE185D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.4),
                blurRadius: 40,
                spreadRadius: 10,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🎁 Header
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.card_giftcard, color: Colors.amber, size: 32),
                  const SizedBox(width: 12),
                  Text(
                    'حزمة البداية',
                    style: GoogleFonts.cairo(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.3, end: 0),
              
              const SizedBox(height: 8),
              
              // ⏰ Timer Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.amber.withOpacity(0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.timer, color: Colors.amber, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'عرض لفترة محدودة',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
              
              const SizedBox(height: 24),
              
              // 💎 Rewards Grid
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Column(
                  children: [
                    _buildRewardItem(
                      icon: Icons.monetization_on,
                      color: Colors.amber,
                      label: '1000',
                      sublabel: 'عملة ذهبية',
                    ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
                    
                    const SizedBox(height: 16),
                    
                    _buildRewardItem(
                      icon: Icons.diamond,
                      color: Colors.cyan,
                      label: '50',
                      sublabel: 'ماسة',
                    ).animate().fadeIn(delay: 400.ms, duration: 400.ms),
                    
                    const SizedBox(height: 16),
                    
                    _buildRewardItem(
                      icon: Icons.confirmation_number,
                      color: Colors.orange,
                      label: '5',
                      sublabel: 'تذكرة ساحة',
                    ).animate().fadeIn(delay: 500.ms, duration: 400.ms),
                    
                    const SizedBox(height: 16),
                    
                    _buildRewardItem(
                      icon: Icons.block,
                      color: Colors.green,
                      label: 'بدون إعلانات',
                      sublabel: 'إزالة الإعلانات',
                    ).animate().fadeIn(delay: 600.ms, duration: 400.ms),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // 💰 Price Tag
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 5,
                    )
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '\$0.99',
                      style: GoogleFonts.cairo(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'فقط',
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ).animate().scale(delay: 700.ms, duration: 400.ms, curve: Curves.elasticOut),
              
              const SizedBox(height: 24),
              
              // 🔘 Purchase Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isPurchasing ? null : () => _handlePurchase(context, userProvider),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.purple,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                  child: _isPurchasing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.shopping_cart, size: 24),
                            const SizedBox(width: 12),
                            Text(
                              'اشترِ الآن',
                              style: GoogleFonts.cairo(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
              ).animate().fadeIn(delay: 800.ms, duration: 400.ms)
               .shimmer(duration: 2.seconds, color: Colors.amber.withOpacity(0.3)),
              ),
              const SizedBox(height: 16),
              
              // ❌ Close Button
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'لا شكراً، لاحقاً',
                  style: GoogleFonts.cairo(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ).animate().fadeIn(delay: 900.ms, duration: 400.ms),
            ],
          ),
        ).animate().scale(curve: Curves.elasticOut, duration: 600.ms),
      ),
    );
  }

  Widget _buildRewardItem({
    required IconData icon,
    required Color color,
    required String label,
    required String sublabel,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              Text(
                sublabel,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handlePurchase(BuildContext context, UserProvider userProvider) async {
    setState(() => _isPurchasing = true);

    try {
      final result = await userProvider.purchaseStarterPack(
        productId: 'starter_pack',
        amountUsd: 0.99,
      );

      if (mounted) {
        setState(() => _isPurchasing = false);

        if (result['success'] == true) {
          // Show success dialog
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
              title: Text(
                '🎉 تم الشراء بنجاح!',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'حصلت على:',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '+${result['coins']} عملة ذهبية',
                    style: GoogleFonts.cairo(color: Colors.amber),
                  ),
                  Text(
                    '+${result['diamonds']} ماسة',
                    style: GoogleFonts.cairo(color: Colors.cyan),
                  ),
                  Text(
                    '+${result['arenaTickets']} تذكرة ساحة',
                    style: GoogleFonts.cairo(color: Colors.orange),
                  ),
                  if (result['adsRemoved'] == true)
                    Text(
                      '✓ إزالة الإعلانات',
                      style: GoogleFonts.cairo(color: Colors.green),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close success dialog
                    Navigator.of(context).pop(); // Close starter pack dialog
                  },
                  child: Text(
                    'ممتاز!',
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
                result['error'] ?? 'فشل الشراء',
                style: GoogleFonts.cairo(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isPurchasing = false);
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
