// lib/screens/admin/admin_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/admin_service.dart';
import '../../utils/constants.dart';
import '../../l10n/l10n_extension.dart';
import 'puzzles/puzzle_list_screen.dart';
import 'tabs/legal_management_tab.dart';

// ═══════════════════════════════════════════════════════════════
// 🎛️ ADMIN DASHBOARD SCREEN
// ═══════════════════════════════════════════════════════════════

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AdminService _adminService = AdminService();

  // Stats
  int _totalUsers = 0;
  int _totalPuzzles = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadStats();
  }

  Future<void> _loadStats() async {
    final users = await _adminService.getTotalUsersCount();
    final puzzles = await _adminService.getTotalPuzzlesCount();
    
    if (mounted) {
      setState(() {
        _totalUsers = users;
        _totalPuzzles = puzzles;
        _isLoadingStats = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          '🎛️ ${context.l10n.adminDashboard}',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFE94560),
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          isScrollable: true,
          tabs: [
            Tab(icon: const Icon(Icons.people), text: context.l10n.players),
            Tab(icon: const Icon(Icons.extension), text: context.l10n.puzzles),
            Tab(icon: const Icon(Icons.store), text: context.l10n.shop),
            Tab(icon: const Icon(Icons.settings), text: context.l10n.game),
            Tab(icon: const Icon(Icons.gavel), text: context.isArabic ? 'قانوني' : 'Legal'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Stats Header
          _buildStatsHeader(),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _UsersTab(adminService: _adminService),
                const PuzzleListScreen(),
                _ShopTab(adminService: _adminService),
                _GameTab(adminService: _adminService),
                const LegalManagementTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          _StatCard(
            icon: Icons.people,
            label: context.l10n.players,
            value: _isLoadingStats ? '...' : '$_totalUsers',
            color: const Color(0xFF00D9FF),
          ),
          const SizedBox(width: 16),
          _StatCard(
            icon: Icons.extension,
            label: context.l10n.puzzles,
            value: _isLoadingStats ? '...' : '$_totalPuzzles',
            color: const Color(0xFFE94560),
          ),
        ],
      ),
    ).animate().fadeIn();
  }
}

// ═══════════════════════════════════════════════════════════════
// 📊 STAT CARD
// ═══════════════════════════════════════════════════════════════

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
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
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.cairo(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 👥 USERS TAB
// ═══════════════════════════════════════════════════════════════

class _UsersTab extends StatefulWidget {
  final AdminService adminService;

  const _UsersTab({required this.adminService});

  @override
  State<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<_UsersTab> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final users = await widget.adminService.getAllUsers(limit: 50);
    if (mounted) {
      setState(() {
        _users = users;
        _isLoading = false;
      });
    }
  }

  Future<void> _searchUsers(String query) async {
    if (query.isEmpty) {
      _loadUsers();
      return;
    }
    
    setState(() => _isLoading = true);
    final users = await widget.adminService.searchUsers(query);
    if (mounted) {
      setState(() {
        _users = users;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: context.l10n.searchPlayer,
              hintStyle: const TextStyle(color: Colors.white54),
              prefixIcon: const Icon(Icons.search, color: Colors.white54),
              filled: true,
              fillColor: Colors.white.withOpacity(0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: _searchUsers,
          ),
        ),

        // Users List
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFFE94560)))
              : _users.isEmpty
                  ? Center(
                      child: Text(
                        context.l10n.noPlayers,
                        style: GoogleFonts.cairo(color: Colors.white54),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadUsers,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _users.length,
                        itemBuilder: (context, index) {
                          final user = _users[index];
                          return _UserCard(
                            user: user,
                            onTap: () => _showUserDialog(user),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  void _showUserDialog(Map<String, dynamic> user) {
    final profile = user['profile'] as Map<String, dynamic>? ?? {};
    final currency = user['currency'] as Map<String, dynamic>? ?? {};
    final energy = user['energy'] as Map<String, dynamic>? ?? {};
    final progress = user['progress'] as Map<String, dynamic>? ?? {};
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final coinsController = TextEditingController(
      text: '${currency['coins'] ?? 0}',
    );
    final diamondsController = TextEditingController(
      text: '${currency['diamonds'] ?? 0}',
    );
    final heartsController = TextEditingController(
      text: '${energy['current_hearts'] ?? 0}',
    );
    final levelController = TextEditingController(
      text: '${progress['current_level'] ?? 1}',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFE94560),
              child: Icon(Icons.person, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile['username'] ?? 'Unknown',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    user['uid'] ?? '',
                    style: const TextStyle(color: Colors.white38, fontSize: 10),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _EditField(
                label: '💰 ${context.l10n.coins}',
                controller: coinsController,
                icon: Icons.monetization_on,
              ),
              const SizedBox(height: 12),
              _EditField(
                label: '💎 ${context.l10n.diamonds}',
                controller: diamondsController,
                icon: Icons.diamond,
              ),
              const SizedBox(height: 12),
              _EditField(
                label: '❤️ ${context.l10n.hearts}',
                controller: heartsController,
                icon: Icons.favorite,
              ),
              const SizedBox(height: 12),
              _EditField(
                label: '🏆 ${context.l10n.level}',
                controller: levelController,
                icon: Icons.emoji_events,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              context.l10n.cancel,
              style: GoogleFonts.cairo(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE94560),
            ),
            onPressed: () async {
              final uid = user['uid'] as String;
              
              await widget.adminService.updateUserCoins(
                uid,
                int.tryParse(coinsController.text) ?? 0,
              );
              await widget.adminService.updateUserDiamonds(
                uid,
                int.tryParse(diamondsController.text) ?? 0,
              );
              await widget.adminService.updateUserHearts(
                uid,
                int.tryParse(heartsController.text) ?? 0,
              );
              await widget.adminService.updateUserLevel(
                uid,
                int.tryParse(levelController.text) ?? 1,
              );

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.l10n.dataUpdated),
                    backgroundColor: AppColors.success,
                  ),
                );
                _loadUsers();
              }
            },
            child: Text(
              context.l10n.save,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onTap;

  const _UserCard({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final profile = user['profile'] as Map<String, dynamic>? ?? {};
    final currency = user['currency'] as Map<String, dynamic>? ?? {};
    final progress = user['progress'] as Map<String, dynamic>? ?? {};

    return Card(
      color: Colors.white.withOpacity(0.05),
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(
          backgroundColor: Color(0xFF533483),
          child: Icon(Icons.person, color: Colors.white),
        ),
        title: Text(
          profile['username'] ?? 'Unknown',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Row(
          children: [
            Icon(Icons.monetization_on, color: AppColors.coin, size: 14),
            const SizedBox(width: 2),
            Text(
              '${currency['coins'] ?? 0}',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(width: 8),
            Icon(Icons.diamond, color: AppColors.diamond, size: 14),
            const SizedBox(width: 2),
            Text(
              '${currency['diamonds'] ?? 0}',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(width: 8),
            Text(
              'Lv.${progress['current_level'] ?? 1}',
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ),
        trailing: const Icon(Icons.edit, color: Colors.white38),
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;

  const _EditField({
    required this.label,
    required this.controller,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.cairo(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white38),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🛍️ SHOP TAB
// ═══════════════════════════════════════════════════════════════

class _ShopTab extends StatefulWidget {
  final AdminService adminService;

  const _ShopTab({required this.adminService});

  @override
  State<_ShopTab> createState() => _ShopTabState();
}

class _ShopTabState extends State<_ShopTab> {
  Map<String, dynamic>? _config;
  bool _isLoading = true;

  // Controllers
  final _hintCostController = TextEditingController();
  final _skipCostController = TextEditingController();
  final _adRewardController = TextEditingController();
  final _energyCostController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    setState(() => _isLoading = true);
    final config = await widget.adminService.getGameConfig();
    
    if (mounted && config != null) {
      final gameRules = config['game_settings']?['game_rules'] ?? {};
      
      _hintCostController.text = '${gameRules['hint_cost_coins'] ?? 50}';
      _skipCostController.text = '${gameRules['skip_cost_coins'] ?? 100}';
      _adRewardController.text = '${gameRules['ad_reward_coins'] ?? 100}';
      _energyCostController.text = '${gameRules['energy_cost_coins'] ?? 30}';

      setState(() {
        _config = config;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveConfig() async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    final success = await widget.adminService.updateGameRules(
      hintCostCoins: int.tryParse(_hintCostController.text),
      skipCostCoins: int.tryParse(_skipCostController.text),
      adRewardCoins: int.tryParse(_adRewardController.text),
      energyCostCoins: int.tryParse(_energyCostController.text),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success 
            ? (isArabic ? 'تم الحفظ بنجاح' : 'Saved successfully')
            : (isArabic ? 'فشل الحفظ' : 'Save failed')),
          backgroundColor: success ? AppColors.success : AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE94560)),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '💰 ${context.l10n.coinsCosts}',
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          _ConfigCard(
            title: context.l10n.hintCost,
            subtitle: context.l10n.hintCostDesc,
            controller: _hintCostController,
            icon: Icons.lightbulb,
            color: AppColors.warning,
          ),

          _ConfigCard(
            title: context.l10n.skipCost,
            subtitle: context.l10n.skipCostDesc,
            controller: _skipCostController,
            icon: Icons.skip_next,
            color: AppColors.info,
          ),

          _ConfigCard(
            title: context.l10n.adReward,
            subtitle: context.l10n.adRewardDesc,
            controller: _adRewardController,
            icon: Icons.videocam,
            color: AppColors.success,
          ),

          _ConfigCard(
            title: context.l10n.energyCost,
            subtitle: context.l10n.energyCostDesc,
            controller: _energyCostController,
            icon: Icons.favorite,
            color: AppColors.energy,
          ),

          const SizedBox(height: 24),

          // Save Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _saveConfig,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE94560),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.save),
              label: Text(
                context.l10n.saveChanges,
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfigCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final TextEditingController controller;
  final IconData icon;
  final Color color;

  const _ConfigCard({
    required this.title,
    required this.subtitle,
    required this.controller,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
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
                  title,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 80,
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
                fillColor: Colors.white.withOpacity(0.1),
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

// ═══════════════════════════════════════════════════════════════
// ⚙️ GAME TAB
// ═══════════════════════════════════════════════════════════════

class _GameTab extends StatefulWidget {
  final AdminService adminService;

  const _GameTab({required this.adminService});

  @override
  State<_GameTab> createState() => _GameTabState();
}

class _GameTabState extends State<_GameTab> {
  bool _isLoading = true;

  final _maxHeartsController = TextEditingController();
  final _refillTimeController = TextEditingController();
  int _puzzlesPerLevel = 3;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    setState(() => _isLoading = true);
    final config = await widget.adminService.getGameConfig();
    
    if (mounted && config != null) {
      final energySystem = config['game_settings']?['energy_system'] ?? {};
      
      _maxHeartsController.text = '${energySystem['max_hearts'] ?? 5}';
      _refillTimeController.text = '${energySystem['refill_time_minutes'] ?? 15}';
      _puzzlesPerLevel = config['game_settings']?['puzzles_per_level'] ?? 3;

      setState(() => _isLoading = false);
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveConfig() async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    final success = await widget.adminService.updateGameRules(
      puzzlesPerLevel: _puzzlesPerLevel,
    ) && await widget.adminService.updateEnergyConfig(
      maxHearts: int.tryParse(_maxHeartsController.text),
      refillTimeMinutes: int.tryParse(_refillTimeController.text),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success 
            ? (isArabic ? 'تم الحفظ بنجاح' : 'Saved successfully')
            : (isArabic ? 'فشل الحفظ' : 'Save failed')),
          backgroundColor: success ? AppColors.success : AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE94560)),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '❤️ ${context.l10n.energySystem}',
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          _ConfigCard(
            title: context.l10n.maxHearts,
            subtitle: context.l10n.maxHeartsDesc,
            controller: _maxHeartsController,
            icon: Icons.favorite,
            color: AppColors.energy,
          ),

          _ConfigCard(
            title: context.l10n.refillTime,
            subtitle: context.l10n.refillTimeDesc,
            controller: _refillTimeController,
            icon: Icons.timer,
            color: AppColors.info,
          ),

          const SizedBox(height: 24),

          Text(
            '🧩 ${context.isArabic ? 'الألغاز لكل مستوى' : 'Puzzles Per Level'}',
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE94560).withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${context.isArabic ? 'العدد' : 'Count'}: $_puzzlesPerLevel',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const Icon(Icons.extension, color: Color(0xFFE94560)),
                  ],
                ),
                Slider(
                  value: _puzzlesPerLevel.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  activeColor: const Color(0xFFE94560),
                  inactiveColor: Colors.white12,
                  onChanged: (value) {
                    setState(() {
                      _puzzlesPerLevel = value.toInt();
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Save Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _saveConfig,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE94560),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.save),
              label: Text(
                context.l10n.saveChanges,
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
