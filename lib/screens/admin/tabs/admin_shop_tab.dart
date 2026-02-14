// lib/screens/admin/tabs/admin_shop_tab.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/audit_log_model.dart';
import '../../../services/admin_service_enhanced.dart';
import '../../../widgets/admin_widgets.dart';
import '../../../l10n/l10n_extension.dart';

// ═══════════════════════════════════════════════════════════════
// 🛍️ ADMIN SHOP TAB
// ═══════════════════════════════════════════════════════════════

class AdminShopTab extends StatefulWidget {
  const AdminShopTab({super.key});

  @override
  State<AdminShopTab> createState() => _AdminShopTabState();
}

class _AdminShopTabState extends State<AdminShopTab>
    with SingleTickerProviderStateMixin {
  final EnhancedAdminService _adminService = EnhancedAdminService();
  late TabController _tabController;

  List<ShopOffer> _offers = [];
  Map<String, dynamic>? _config;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final offers = await _adminService.getOffers();
    final config = await _adminService.getGameConfig();

    if (mounted) {
      setState(() {
        _offers = offers;
        _config = config;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab Bar
        Container(
          color: AdminColors.surface,
          child: TabBar(
            controller: _tabController,
            indicatorColor: AdminColors.primary,
            indicatorWeight: 3,
            labelColor: AdminColors.primary,
            unselectedLabelColor: AdminColors.textSecondary,
            labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            tabs: [
              Tab(icon: const Icon(Icons.local_offer), text: context.l10n.offers),
              Tab(icon: const Icon(Icons.monetization_on), text: context.l10n.costs),
              Tab(icon: const Icon(Icons.analytics), text: context.l10n.statistics),
            ],
          ),
        ),

        // Tab Content
        Expanded(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AdminColors.primary),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOffersTab(),
                    _buildCostsTab(),
                    _buildStatsTab(),
                  ],
                ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 🏷️ OFFERS TAB
  // ═══════════════════════════════════════════════════════════════

  Widget _buildOffersTab() {
    return Column(
      children: [
        // Toolbar
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GradientButton(
                text: context.l10n.addOffer,
                icon: Icons.add,
                gradient: AdminColors.primaryGradient,
                onPressed: () => _showAddOfferDialog(),
              ),
            ],
          ),
        ),

        // Offers List
        Expanded(
          child: _offers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.local_offer_outlined,
                        size: 80,
                        color: AdminColors.textSecondary.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.noOffers,
                        style: GoogleFonts.cairo(
                          color: AdminColors.textSecondary,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _offers.length,
                  itemBuilder: (context, index) {
                    final offer = _offers[index];
                    return _OfferCard(
                      offer: offer,
                      onEdit: () => _editOffer(offer),
                      onToggle: () => _toggleOffer(offer),
                      onDelete: () => _deleteOffer(offer),
                    ).animate().fadeIn(delay: Duration(milliseconds: 50 * index));
                  },
                ),
        ),
      ],
    );
  }

  void _showAddOfferDialog() {
    final titleController = TextEditingController();
    final titleArController = TextEditingController();
    final descController = TextEditingController();
    final descArController = TextEditingController();
    final coinsController = TextEditingController();
    final diamondsController = TextEditingController();
    final originalPriceController = TextEditingController();
    final discountedPriceController = TextEditingController();
    String selectedType = 'coins';
    int discountPercent = 0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AdminColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'إضافة عرض جديد',
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Type
                  _DialogDropdown(
                    label: 'نوع العرض',
                    value: selectedType,
                    items: const [
                      DropdownMenuItem(value: 'coins', child: Text('عملات')),
                      DropdownMenuItem(value: 'diamonds', child: Text('ماس')),
                      DropdownMenuItem(value: 'bundle', child: Text('حزمة')),
                    ],
                    onChanged: (v) => setDialogState(() => selectedType = v!),
                  ),
                  const SizedBox(height: 16),

                  // Title English
                  _DialogTextField(
                    controller: titleController,
                    label: 'العنوان (إنجليزي)',
                    hint: 'Enter title...',
                  ),
                  const SizedBox(height: 12),

                  // Title Arabic
                  _DialogTextField(
                    controller: titleArController,
                    label: 'العنوان (عربي)',
                    hint: 'أدخل العنوان...',
                  ),
                  const SizedBox(height: 16),

                  // Amounts Row
                  Row(
                    children: [
                      Expanded(
                        child: _DialogTextField(
                          controller: coinsController,
                          label: 'العملات',
                          hint: '0',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DialogTextField(
                          controller: diamondsController,
                          label: 'الماس',
                          hint: '0',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Prices Row
                  Row(
                    children: [
                      Expanded(
                        child: _DialogTextField(
                          controller: originalPriceController,
                          label: 'السعر الأصلي (\$)',
                          hint: '0.00',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DialogTextField(
                          controller: discountedPriceController,
                          label: 'السعر بعد الخصم (\$)',
                          hint: '0.00',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Discount Slider
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'نسبة الخصم: $discountPercent%',
                        style: GoogleFonts.cairo(color: AdminColors.textSecondary),
                      ),
                      Slider(
                        value: discountPercent.toDouble(),
                        min: 0,
                        max: 100,
                        divisions: 20,
                        activeColor: AdminColors.primary,
                        onChanged: (v) {
                          setDialogState(() => discountPercent = v.toInt());
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'إلغاء',
                style: GoogleFonts.cairo(color: AdminColors.textSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
              ),
              onPressed: () async {
                final offer = ShopOffer(
                  id: '',
                  title: titleController.text,
                  titleAr: titleArController.text,
                  description: descController.text,
                  descriptionAr: descArController.text,
                  type: selectedType,
                  coinsAmount: int.tryParse(coinsController.text),
                  diamondsAmount: int.tryParse(diamondsController.text),
                  originalPrice:
                      double.tryParse(originalPriceController.text) ?? 0,
                  discountedPrice:
                      double.tryParse(discountedPriceController.text) ?? 0,
                  discountPercent: discountPercent,
                  startDate: DateTime.now(),
                  endDate: DateTime.now().add(const Duration(days: 7)),
                  isActive: true,
                  createdAt: DateTime.now(),
                );

                await _adminService.createOffer(offer);

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم إنشاء العرض'),
                      backgroundColor: AdminColors.success,
                    ),
                  );
                  _loadData();
                }
              },
              child: Text(
                'إضافة',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editOffer(ShopOffer offer) {
    final titleController = TextEditingController(text: offer.title);
    final titleArController = TextEditingController(text: offer.titleAr);
    final descController = TextEditingController(text: offer.description);
    final descArController = TextEditingController(text: offer.descriptionAr);
    final coinsController = TextEditingController(text: '${offer.coinsAmount ?? 0}');
    final diamondsController = TextEditingController(text: '${offer.diamondsAmount ?? 0}');
    final originalPriceController = TextEditingController(text: '${offer.originalPrice}');
    final discountedPriceController = TextEditingController(text: '${offer.discountedPrice}');
    String selectedType = offer.type;
    int discountPercent = offer.discountPercent;
    bool isActive = offer.isActive;

    showDialog(
      context: context,
      builder: (context) {
        bool isLoading = false;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            backgroundColor: AdminColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                const Icon(Icons.edit, color: AdminColors.warning),
                const SizedBox(width: 12),
                Text(
                  'تعديل العرض',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 500,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Type
                    _DialogDropdown(
                      label: 'نوع العرض',
                      value: selectedType,
                      items: const [
                        DropdownMenuItem(value: 'coins', child: Text('عملات')),
                        DropdownMenuItem(value: 'diamonds', child: Text('ماس')),
                        DropdownMenuItem(value: 'bundle', child: Text('حزمة')),
                      ],
                      onChanged: (v) => setDialogState(() => selectedType = v!),
                    ),
                    const SizedBox(height: 16),

                    // Title English
                    _DialogTextField(
                      controller: titleController,
                      label: 'العنوان (إنجليزي)',
                      hint: 'Enter title...',
                    ),
                    const SizedBox(height: 12),

                    // Title Arabic
                    _DialogTextField(
                      controller: titleArController,
                      label: 'العنوان (عربي)',
                      hint: 'أدخل العنوان...',
                    ),
                    const SizedBox(height: 16),

                    // Amounts Row
                    Row(
                      children: [
                        Expanded(
                          child: _DialogTextField(
                            controller: coinsController,
                            label: 'العملات',
                            hint: '0',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DialogTextField(
                            controller: diamondsController,
                            label: 'الماس',
                            hint: '0',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Prices Row
                    Row(
                      children: [
                        Expanded(
                          child: _DialogTextField(
                            controller: originalPriceController,
                            label: 'السعر الأصلي (\$)',
                            hint: '0.00',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DialogTextField(
                            controller: discountedPriceController,
                            label: 'السعر بعد الخصم (\$)',
                            hint: '0.00',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Discount Slider
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'نسبة الخصم: $discountPercent%',
                          style: GoogleFonts.cairo(color: AdminColors.textSecondary),
                        ),
                        Slider(
                          value: discountPercent.toDouble(),
                          min: 0,
                          max: 100,
                          divisions: 20,
                          activeColor: AdminColors.primary,
                          onChanged: (v) {
                            setDialogState(() => discountPercent = v.toInt());
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Active Switch
                    Row(
                      children: [
                        Text(
                          'نشط',
                          style: GoogleFonts.cairo(color: AdminColors.textSecondary),
                        ),
                        const Spacer(),
                        Switch(
                          value: isActive,
                          activeColor: AdminColors.success,
                          onChanged: (v) => setDialogState(() => isActive = v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'إلغاء',
                  style: GoogleFonts.cairo(color: AdminColors.textSecondary),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AdminColors.warning),
                onPressed: isLoading
                    ? null
                    : () async {
                        setDialogState(() => isLoading = true);

                        final updates = {
                          'title': titleController.text,
                          'title_ar': titleArController.text,
                          'description': descController.text,
                          'description_ar': descArController.text,
                          'type': selectedType,
                          'coins_amount': int.tryParse(coinsController.text),
                          'diamonds_amount': int.tryParse(diamondsController.text),
                          'original_price': double.tryParse(originalPriceController.text) ?? 0,
                          'discounted_price': double.tryParse(discountedPriceController.text) ?? 0,
                          'discount_percent': discountPercent,
                          'is_active': isActive,
                        };

                        final success = await _adminService.updateOffer(offer.id, updates);

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                success ? 'تم تحديث العرض بنجاح' : 'فشل تحديث العرض',
                                style: GoogleFonts.cairo(),
                              ),
                              backgroundColor: success ? AdminColors.success : AdminColors.error,
                            ),
                          );
                          if (success) _loadData();
                        }
                      },
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text('حفظ', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _toggleOffer(ShopOffer offer) async {
    await _adminService.updateOffer(offer.id, {
      'is_active': !offer.isActive,
    });
    _loadData();
  }

  Future<void> _deleteOffer(ShopOffer offer) async {
    final confirmed = await AdminConfirmDialog.show(
      context,
      title: 'حذف العرض',
      message: 'هل أنت متأكد من حذف "${offer.titleAr}"؟',
      confirmText: 'حذف',
      confirmColor: AdminColors.error,
      icon: Icons.delete_forever,
    );

    if (confirmed && mounted) {
      await _adminService.deleteOffer(offer.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف العرض'),
          backgroundColor: AdminColors.error,
        ),
      );
      _loadData();
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 💰 COSTS TAB
  // ═══════════════════════════════════════════════════════════════

  Widget _buildCostsTab() {
    final gameRules = _config?['game_settings']?['game_rules'] ?? {};
    final energySystem = _config?['game_settings']?['energy_system'] ?? {};

    final hintCostController = TextEditingController(
      text: '${gameRules['hint_cost_coins'] ?? 50}',
    );
    final skipCostController = TextEditingController(
      text: '${gameRules['skip_cost_coins'] ?? 100}',
    );
    final adRewardController = TextEditingController(
      text: '${gameRules['ad_reward_coins'] ?? 100}',
    );
    final energyCostController = TextEditingController(
      text: '${gameRules['energy_cost_coins'] ?? 30}',
    );
    final maxHeartsController = TextEditingController(
      text: '${energySystem['max_hearts'] ?? 5}',
    );
    final refillTimeController = TextEditingController(
      text: '${energySystem['refill_time_minutes'] ?? 15}',
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Game Rules Section
          AdminInfoCard(
            title: '💰 تكاليف العملات',
            child: Column(
              children: [
                _CostConfigRow(
                  icon: Icons.lightbulb,
                  label: 'تكلفة التلميح',
                  subtitle: 'عدد العملات لكل تلميح',
                  controller: hintCostController,
                  color: AdminColors.warning,
                ),
                const SizedBox(height: 16),
                _CostConfigRow(
                  icon: Icons.skip_next,
                  label: 'تكلفة التخطي',
                  subtitle: 'عدد العملات لتخطي لغز',
                  controller: skipCostController,
                  color: AdminColors.info,
                ),
                const SizedBox(height: 16),
                _CostConfigRow(
                  icon: Icons.videocam,
                  label: 'مكافأة الإعلان',
                  subtitle: 'عملات لكل إعلان',
                  controller: adRewardController,
                  color: AdminColors.success,
                ),
                const SizedBox(height: 16),
                _CostConfigRow(
                  icon: Icons.favorite,
                  label: 'تكلفة الطاقة',
                  subtitle: 'عملات لكل قلب',
                  controller: energyCostController,
                  color: AdminColors.primary,
                ),
              ],
            ),
          ).animate().fadeIn(),

          const SizedBox(height: 24),

          // Energy System Section
          AdminInfoCard(
            title: '❤️ نظام الطاقة',
            child: Column(
              children: [
                _CostConfigRow(
                  icon: Icons.favorite,
                  label: 'أقصى عدد قلوب',
                  subtitle: 'الحد الأقصى للقلوب',
                  controller: maxHeartsController,
                  color: AdminColors.primary,
                ),
                const SizedBox(height: 16),
                _CostConfigRow(
                  icon: Icons.timer,
                  label: 'وقت التعبئة (دقائق)',
                  subtitle: 'دقائق لتعبئة قلب واحد',
                  controller: refillTimeController,
                  color: AdminColors.accent,
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms),

          const SizedBox(height: 24),

          // Save Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: GradientButton(
              text: 'حفظ التغييرات',
              icon: Icons.save,
              gradient: AdminColors.primaryGradient,
              onPressed: () async {
                await _adminService.updateGameConfigWithLog(
                  {
                    'game_settings.game_rules.hint_cost_coins':
                        int.tryParse(hintCostController.text),
                    'game_settings.game_rules.skip_cost_coins':
                        int.tryParse(skipCostController.text),
                    'game_settings.game_rules.ad_reward_coins':
                        int.tryParse(adRewardController.text),
                    'game_settings.game_rules.energy_cost_coins':
                        int.tryParse(energyCostController.text),
                    'game_settings.energy_system.max_hearts':
                        int.tryParse(maxHeartsController.text),
                    'game_settings.energy_system.refill_time_minutes':
                        int.tryParse(refillTimeController.text),
                  },
                  'تحديث إعدادات المتجر والطاقة',
                );

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم حفظ الإعدادات'),
                      backgroundColor: AdminColors.success,
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 📊 STATS TAB
  // ═══════════════════════════════════════════════════════════════

  Widget _buildStatsTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Revenue Stats - Use LayoutBuilder for responsive aspect ratio
          LayoutBuilder(
            builder: (context, constraints) {
              // Calculate a safe aspect ratio based on available width
              final cardWidth = (constraints.maxWidth - 16) / 2;
              final cardHeight = cardWidth * 0.75; // Taller cards to prevent overflow
              final aspectRatio = cardWidth / cardHeight;
              
              return GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: aspectRatio.clamp(1.0, 1.3), // Limit aspect ratio
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildShopStatCard(
                    title: 'المشتريات',
                    titleEn: 'Purchases',
                    value: '0',
                    subtitle: isArabic ? 'هذا الشهر' : 'This month',
                    icon: Icons.shopping_cart_rounded,
                    color: AdminColors.info,
                    isDark: isDark,
                  ),
                  _buildShopStatCard(
                    title: 'الإيرادات',
                    titleEn: 'Revenue',
                    value: '\$0.00',
                    subtitle: isArabic ? 'هذا الشهر' : 'This month',
                    icon: Icons.attach_money_rounded,
                    color: AdminColors.success,
                    isDark: isDark,
                  ),
                  _buildShopStatCard(
                    title: 'العروض النشطة',
                    titleEn: 'Active Offers',
                    value: '${_offers.where((o) => o.isCurrentlyActive).length}',
                    subtitle: isArabic ? 'من ${_offers.length}' : 'of ${_offers.length}',
                    icon: Icons.local_offer_rounded,
                    color: AdminColors.primary,
                    isDark: isDark,
                  ),
                  _buildShopStatCard(
                    title: 'الإعلانات',
                    titleEn: 'Ads Watched',
                    value: '0',
                    subtitle: isArabic ? 'اليوم' : 'Today',
                    icon: Icons.videocam_rounded,
                    color: AdminColors.warning,
                    isDark: isDark,
                  ),
                ],
              );
            },
          ).animate().fadeIn(),

          const SizedBox(height: 24),

          // Purchase History
          AdminInfoCard(
            title: '📜 سجل المشتريات الأخيرة',
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 60,
                      color: AdminColors.textSecondary.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'لا توجد مشتريات',
                      style: GoogleFonts.cairo(
                        color: AdminColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(delay: 100.ms),
        ],
      ),
    );
  }

  Widget _buildShopStatCard({
    required String title,
    required String titleEn,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final displayTitle = isArabic ? title : titleEn;
    final surfaceColor = isDark ? AdminColors.surface : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  displayTitle,
                  style: GoogleFonts.cairo(
                    color: textColor.withOpacity(0.7),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: isArabic ? Alignment.centerRight : Alignment.centerLeft,
            child: Text(
              value,
              style: GoogleFonts.cairo(
                color: textColor,
                fontSize: 26,
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.cairo(
              color: textColor.withOpacity(0.5),
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🧩 HELPER WIDGETS
// ═══════════════════════════════════════════════════════════════

class _OfferCard extends StatelessWidget {
  final ShopOffer offer;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _OfferCard({
    required this.offer,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AdminColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: offer.isCurrentlyActive
              ? AdminColors.success.withOpacity(0.5)
              : AdminColors.divider,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: offer.isCurrentlyActive
                    ? AdminColors.successGradient
                    : LinearGradient(
                        colors: [
                          AdminColors.textSecondary.withOpacity(0.3),
                          AdminColors.textSecondary.withOpacity(0.1),
                        ],
                      ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _getOfferIcon(offer.type),
                color: Colors.white,
                size: 28,
              ),
            ),

            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        offer.titleAr.isNotEmpty ? offer.titleAr : offer.title,
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (offer.discountPercent > 0)
                        StatusBadge(
                          text: '-${offer.discountPercent}%',
                          color: AdminColors.error,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (offer.coinsAmount != null && offer.coinsAmount! > 0) ...[
                        const Icon(Icons.monetization_on,
                            color: AdminColors.warning, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${offer.coinsAmount}',
                          style: GoogleFonts.cairo(
                            color: AdminColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      if (offer.diamondsAmount != null &&
                          offer.diamondsAmount! > 0) ...[
                        const Icon(Icons.diamond,
                            color: AdminColors.accent, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${offer.diamondsAmount}',
                          style: GoogleFonts.cairo(
                            color: AdminColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (offer.discountedPrice != offer.originalPrice)
                        Text(
                          '\$${offer.originalPrice.toStringAsFixed(2)}',
                          style: GoogleFonts.cairo(
                            color: AdminColors.textSecondary,
                            fontSize: 12,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      const SizedBox(width: 8),
                      Text(
                        '\$${offer.discountedPrice.toStringAsFixed(2)}',
                        style: GoogleFonts.cairo(
                          color: AdminColors.success,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Status & Actions
            Column(
              children: [
                StatusBadge(
                  text: offer.isCurrentlyActive
                      ? 'نشط'
                      : offer.isExpired
                          ? 'منتهي'
                          : 'معطل',
                  color: offer.isCurrentlyActive
                      ? AdminColors.success
                      : offer.isExpired
                          ? AdminColors.warning
                          : AdminColors.error,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      color: AdminColors.info,
                      onPressed: onEdit,
                    ),
                    IconButton(
                      icon: Icon(
                        offer.isActive ? Icons.pause : Icons.play_arrow,
                        size: 20,
                      ),
                      color: offer.isActive
                          ? AdminColors.warning
                          : AdminColors.success,
                      onPressed: onToggle,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 20),
                      color: AdminColors.error,
                      onPressed: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getOfferIcon(String type) {
    switch (type) {
      case 'coins':
        return Icons.monetization_on;
      case 'diamonds':
        return Icons.diamond;
      case 'bundle':
        return Icons.card_giftcard;
      default:
        return Icons.local_offer;
    }
  }
}

class _CostConfigRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final TextEditingController controller;
  final Color color;

  const _CostConfigRow({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.controller,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.cairo(
                    color: AdminColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 100,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: AdminColors.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  const _DialogDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            color: AdminColors.textSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AdminColors.surfaceLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              items: items,
              onChanged: onChanged,
              isExpanded: true,
              dropdownColor: AdminColors.surface,
              style: GoogleFonts.cairo(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _DialogTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;

  const _DialogTextField({
    required this.controller,
    required this.label,
    required this.hint,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            color: AdminColors.textSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: GoogleFonts.cairo(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.cairo(color: AdminColors.textSecondary),
            filled: true,
            fillColor: AdminColors.surfaceLight,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
