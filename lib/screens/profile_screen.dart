// lib/screens/profile_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../providers/language_provider.dart';
import '../providers/user_provider.dart';
import '../utils/constants.dart';
import '../services/audio_service.dart';

// ═══════════════════════════════════════════════════════════════
// 👤 PROFILE SCREEN - شاشة الملف الشخصي
// ═══════════════════════════════════════════════════════════════

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _usernameController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  bool _isEditing = false;
  bool _isSaving = false;

  // قائمة الـ Avatars المتاحة
  final List<String> _avatars = [
    '👤', '🧑', '👨', '👩', '🧔', '👱', '👲', '🧕',
    '🦸', '🦹', '🧙', '🧚', '🧛', '🧜', '🧝', '🧞',
    '🦊', '🐱', '🐶', '🐼', '🦁', '🐯', '🐻', '🐨',
    '🌟', '⭐', '🌙', '☀️', '🔥', '💎', '👑', '🎮',
  ];

  @override
  void initState() {
    super.initState();
    final user = Provider.of<UserProvider>(context, listen: false).user;
    _usernameController.text = user?.profile.username ?? '';
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;
    final profile = user?.profile;
    final progress = user?.progress;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          languageProvider.isRTL ? 'الملف الشخصي' : 'Profile',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ═══════════════════════════════════════════════════
            // 👤 Avatar Section
            // ═══════════════════════════════════════════════════
            _buildAvatarSection(profile?.avatar, userProvider, languageProvider),
            
            const SizedBox(height: 24),
            
            // ═══════════════════════════════════════════════════
            // ✏️ Username Section
            // ═══════════════════════════════════════════════════
            _buildUsernameSection(profile?.username ?? '', userProvider, languageProvider),
            
            const SizedBox(height: 32),
            
            // ═══════════════════════════════════════════════════
            // 📊 Stats Section
            // ═══════════════════════════════════════════════════
            _buildStatsSection(profile, progress, languageProvider),
            
            const SizedBox(height: 24),
            
            // ═══════════════════════════════════════════════════
            // 🏆 Achievements Section
            // ═══════════════════════════════════════════════════
            _buildAchievementsSection(progress, languageProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarSection(
    String? currentAvatar, 
    UserProvider userProvider,
    LanguageProvider languageProvider,
  ) {
    // Check if it's an image path or emoji
    final isImagePath = currentAvatar != null && 
        (currentAvatar.contains('/') || currentAvatar.contains('\\'));

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar كبير
          GestureDetector(
            onTap: () => _showAvatarOptions(userProvider, languageProvider),
            child: Stack(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: isImagePath ? null : const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    image: isImagePath ? DecorationImage(
                      image: FileImage(File(currentAvatar!)),
                      fit: BoxFit.cover,
                    ) : null,
                  ),
                  child: isImagePath 
                    ? null 
                    : Center(
                        child: Text(
                          currentAvatar ?? '👤',
                          style: const TextStyle(fontSize: 60),
                        ),
                      ),
                ),
                // Edit icon
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          Text(
            languageProvider.isRTL ? 'اضغط لتغيير الصورة' : 'Tap to change photo',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 📷 AVATAR OPTIONS - خيارات تغيير الصورة
  // ═══════════════════════════════════════════════════════════

  void _showAvatarOptions(UserProvider userProvider, LanguageProvider languageProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            const SizedBox(height: 24),
            
            Text(
              languageProvider.isRTL ? 'اختر صورتك' : 'Choose Photo',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Options Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // 📷 Camera Option
                _buildPhotoOption(
                  icon: Icons.camera_alt,
                  label: languageProvider.isRTL ? 'الكاميرا' : 'Camera',
                  color: AppColors.primary,
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera, userProvider);
                  },
                ),
                
                // 🖼️ Gallery Option
                _buildPhotoOption(
                  icon: Icons.photo_library,
                  label: languageProvider.isRTL ? 'المعرض' : 'Gallery',
                  color: AppColors.success,
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery, userProvider);
                  },
                ),
                
                // 😀 Emoji Option
                _buildPhotoOption(
                  icon: Icons.emoji_emotions,
                  label: languageProvider.isRTL ? 'رموز' : 'Emoji',
                  color: AppColors.coin,
                  onTap: () {
                    Navigator.pop(context);
                    _showEmojiPicker(userProvider, languageProvider);
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        AudioService().playTap();
        onTap();
      },
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 📷 PICK IMAGE - اختيار صورة من الكاميرا أو المعرض
  // ═══════════════════════════════════════════════════════════

  Future<void> _pickImage(ImageSource source, UserProvider userProvider) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        // Save image to app directory
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final savedPath = '${appDir.path}/$fileName';
        
        // Copy file to app directory
        await File(pickedFile.path).copy(savedPath);
        
        // Update avatar with file path
        await userProvider.updateAvatar(savedPath);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                Provider.of<LanguageProvider>(context, listen: false).isRTL 
                  ? 'تم تحديث الصورة بنجاح!' 
                  : 'Photo updated successfully!',
              ),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              Provider.of<LanguageProvider>(context, listen: false).isRTL 
                ? 'خطأ في اختيار الصورة' 
                : 'Error selecting photo',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 😀 EMOJI PICKER - اختيار رمز تعبيري
  // ═══════════════════════════════════════════════════════════

  void _showEmojiPicker(UserProvider userProvider, LanguageProvider languageProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.5,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            const SizedBox(height: 20),
            
            Text(
              languageProvider.isRTL ? 'اختر رمزك' : 'Choose Emoji',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Avatar Grid
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: _avatars.length,
                itemBuilder: (context, index) {
                  final avatar = _avatars[index];
                  final isSelected = userProvider.user?.profile.avatar == avatar;
                  
                  return GestureDetector(
                    onTap: () async {
                      AudioService().playTap();
                      await userProvider.updateAvatar(avatar);
                      if (mounted) Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected 
                          ? AppColors.primary.withOpacity(0.2)
                          : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(16),
                        border: isSelected
                          ? Border.all(color: AppColors.primary, width: 3)
                          : null,
                      ),
                      child: Center(
                        child: Text(avatar, style: const TextStyle(fontSize: 32)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsernameSection(
    String currentUsername,
    UserProvider userProvider,
    LanguageProvider languageProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                languageProvider.isRTL ? 'اسم المستخدم' : 'Username',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          if (_isEditing) ...[
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                hintText: languageProvider.isRTL ? 'أدخل اسمك' : 'Enter your name',
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              maxLength: 20,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _isEditing = false;
                        _usernameController.text = currentUsername;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(color: Colors.grey.shade400),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      languageProvider.isRTL ? 'إلغاء' : 'Cancel',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : () => _saveUsername(userProvider, languageProvider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          languageProvider.isRTL ? 'حفظ' : 'Save',
                          style: const TextStyle(color: Colors.white),
                        ),
                  ),
                ),
              ],
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  currentUsername,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _isEditing = true),
                  icon: Icon(Icons.edit, color: AppColors.primary),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsSection(
    dynamic profile,
    dynamic progress,
    LanguageProvider languageProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                languageProvider.isRTL ? 'الإحصائيات' : 'Statistics',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Stats Grid
          Row(
            children: [
              _buildStatCard(
                icon: Icons.star,
                value: '${profile?.level ?? 1}',
                label: languageProvider.isRTL ? 'المستوى' : 'Level',
                color: AppColors.coin,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                icon: Icons.extension,
                value: '${progress?.totalPuzzlesSolved ?? 0}',
                label: languageProvider.isRTL ? 'محلول' : 'Solved',
                color: AppColors.success,
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Row(
            children: [
              _buildStatCard(
                icon: Icons.local_fire_department,
                value: '${progress?.bestStreak ?? 0}',
                label: languageProvider.isRTL ? 'أفضل سلسلة' : 'Best Streak',
                color: Colors.orange,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                icon: Icons.emoji_events,
                value: '${profile?.totalScore ?? 0}',
                label: languageProvider.isRTL ? 'النقاط' : 'Score',
                color: AppColors.diamond,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementsSection(
    dynamic progress,
    LanguageProvider languageProvider,
  ) {
    final achievements = _getAchievements(progress, languageProvider);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.emoji_events, color: AppColors.coin),
              const SizedBox(width: 8),
              Text(
                languageProvider.isRTL ? 'الإنجازات' : 'Achievements',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: achievements.map((a) => _buildAchievementBadge(a)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge(Map<String, dynamic> achievement) {
    final unlocked = achievement['unlocked'] as bool;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: unlocked ? AppColors.coin.withOpacity(0.2) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
        border: unlocked 
          ? Border.all(color: AppColors.coin, width: 2)
          : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            achievement['icon'] as String,
            style: TextStyle(
              fontSize: 20,
              color: unlocked ? null : Colors.grey,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            achievement['name'] as String,
            style: TextStyle(
              fontWeight: unlocked ? FontWeight.bold : FontWeight.normal,
              color: unlocked ? AppColors.textPrimary : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getAchievements(dynamic progress, LanguageProvider lang) {
    final solved = progress?.totalPuzzlesSolved ?? 0;
    final streak = progress?.bestStreak ?? 0;
    
    return [
      {
        'icon': '🌟',
        'name': lang.isRTL ? 'البداية' : 'First Steps',
        'unlocked': solved >= 1,
      },
      {
        'icon': '🎯',
        'name': lang.isRTL ? '10 ألغاز' : '10 Puzzles',
        'unlocked': solved >= 10,
      },
      {
        'icon': '💯',
        'name': lang.isRTL ? '100 لغز' : '100 Puzzles',
        'unlocked': solved >= 100,
      },
      {
        'icon': '🔥',
        'name': lang.isRTL ? 'سلسلة 5' : '5 Streak',
        'unlocked': streak >= 5,
      },
      {
        'icon': '⚡',
        'name': lang.isRTL ? 'سلسلة 10' : '10 Streak',
        'unlocked': streak >= 10,
      },
      {
        'icon': '👑',
        'name': lang.isRTL ? 'سلسلة 25' : '25 Streak',
        'unlocked': streak >= 25,
      },
    ];
  }

  Future<void> _saveUsername(UserProvider userProvider, LanguageProvider languageProvider) async {
    final newName = _usernameController.text.trim();
    if (newName.isEmpty) return;
    
    setState(() => _isSaving = true);
    
    final success = await userProvider.updateUsername(newName);
    
    setState(() {
      _isSaving = false;
      if (success) _isEditing = false;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
              ? (languageProvider.isRTL ? 'تم تحديث الاسم بنجاح' : 'Username updated!')
              : (languageProvider.isRTL ? 'فشل التحديث' : 'Update failed'),
          ),
          backgroundColor: success ? AppColors.success : AppColors.error,
        ),
      );
    }
  }
}
