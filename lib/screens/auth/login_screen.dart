// lib/screens/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firebase_service.dart';
import '../../providers/language_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/constants.dart';
import '../home_screen.dart';
import 'register_screen.dart';

// ═══════════════════════════════════════════════════════════════
// 🔐 LOGIN SCREEN - صفحة تسجيل الدخول الاحترافية
// ═══════════════════════════════════════════════════════════════

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isRTL = languageProvider.isRTL;
    final size = MediaQuery.of(context).size;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary,
                AppColors.primaryDark,
                Color(0xFF1A1A2E),
              ],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    SizedBox(height: size.height * 0.08),

                    // ═══════════════════════════════════════
                    // 🎨 LOGO & TITLE
                    // ═══════════════════════════════════════
                    _buildHeader(isRTL),

                    const SizedBox(height: 40),

                    // ═══════════════════════════════════════
                    // 📝 LOGIN FORM
                    // ═══════════════════════════════════════
                    _buildLoginForm(isRTL),

                    const SizedBox(height: 24),

                    // ═══════════════════════════════════════
                    // 🔗 SOCIAL LOGIN
                    // ═══════════════════════════════════════
                    _buildSocialLogin(isRTL),

                    const SizedBox(height: 32),

                    // ═══════════════════════════════════════
                    // 📝 REGISTER LINK
                    // ═══════════════════════════════════════
                    _buildRegisterLink(isRTL),

                    const SizedBox(height: 20),

                    // ═══════════════════════════════════════
                    // 👻 GUEST MODE
                    // ═══════════════════════════════════════
                    _buildGuestButton(isRTL),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isRTL) {
    return Column(
      children: [
        // Logo
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.psychology_rounded,
            size: 50,
            color: AppColors.primary,
          ),
        ).animate().scale(
          delay: 200.ms,
          duration: 600.ms,
          curve: Curves.elasticOut,
        ),

        const SizedBox(height: 24),

        // Title
        Text(
          isRTL ? 'مرحباً بك!' : 'Welcome Back!',
          style: GoogleFonts.cairo(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ).animate().fadeIn(delay: 400.ms),

        const SizedBox(height: 8),

        Text(
          isRTL ? 'سجل دخولك للمتابعة' : 'Sign in to continue',
          style: GoogleFonts.cairo(
            fontSize: 16,
            color: Colors.white70,
          ),
        ).animate().fadeIn(delay: 500.ms),
      ],
    );
  }

  Widget _buildLoginForm(bool isRTL) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Error message
            if (_errorMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.error.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ).animate().shake(),

            // Email
            _buildTextField(
              controller: _emailController,
              hint: isRTL ? 'البريد الإلكتروني' : 'Email',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return isRTL ? 'أدخل البريد الإلكتروني' : 'Enter email';
                }
                if (!value.contains('@')) {
                  return isRTL ? 'بريد إلكتروني غير صالح' : 'Invalid email';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Password
            _buildTextField(
              controller: _passwordController,
              hint: isRTL ? 'كلمة المرور' : 'Password',
              icon: Icons.lock_outline,
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white54,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return isRTL ? 'أدخل كلمة المرور' : 'Enter password';
                }
                if (value.length < 6) {
                  return isRTL ? '6 أحرف على الأقل' : 'At least 6 characters';
                }
                return null;
              },
            ),

            const SizedBox(height: 12),

            // Forgot Password
            Align(
              alignment: isRTL ? Alignment.centerLeft : Alignment.centerRight,
              child: TextButton(
                onPressed: _handleForgotPassword,
                child: Text(
                  isRTL ? 'نسيت كلمة المرور؟' : 'Forgot Password?',
                  style: GoogleFonts.cairo(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Login Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleEmailLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        isRTL ? 'تسجيل الدخول' : 'Sign In',
                        style: GoogleFonts.cairo(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white54),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        errorStyle: const TextStyle(color: AppColors.error),
      ),
    );
  }

  Widget _buildSocialLogin(bool isRTL) {
    return Column(
      children: [
        // Divider
        Row(
          children: [
            Expanded(child: Divider(color: Colors.white.withOpacity(0.3))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                isRTL ? 'أو تسجيل عبر' : 'Or continue with',
                style: GoogleFonts.cairo(color: Colors.white54, fontSize: 14),
              ),
            ),
            Expanded(child: Divider(color: Colors.white.withOpacity(0.3))),
          ],
        ),

        const SizedBox(height: 20),

        // Social Buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Google
            _SocialButton(
              icon: 'G',
              color: Colors.white,
              textColor: Colors.black87,
              onTap: _handleGoogleLogin,
            ),

            const SizedBox(width: 20),

            // Facebook
            _SocialButton(
              icon: 'f',
              color: const Color(0xFF1877F2),
              textColor: Colors.white,
              onTap: _handleFacebookLogin,
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 800.ms);
  }

  Widget _buildRegisterLink(bool isRTL) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          isRTL ? 'ليس لديك حساب؟' : "Don't have an account?",
          style: GoogleFonts.cairo(color: Colors.white70),
        ),
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RegisterScreen()),
            );
          },
          child: Text(
            isRTL ? 'سجل الآن' : 'Sign Up',
            style: GoogleFonts.cairo(
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 900.ms);
  }

  Widget _buildGuestButton(bool isRTL) {
    return TextButton.icon(
      onPressed: _handleGuestMode,
      icon: const Icon(Icons.person_outline, color: Colors.white54),
      label: Text(
        isRTL ? 'المتابعة كضيف' : 'Continue as Guest',
        style: GoogleFonts.cairo(
          color: Colors.white54,
          fontSize: 14,
        ),
      ),
    ).animate().fadeIn(delay: 1000.ms);
  }

  // ═══════════════════════════════════════════════════════════════
  // 🔧 HANDLERS
  // ═══════════════════════════════════════════════════════════════

  Future<void> _handleEmailLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await FirebaseService().signInWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (user != null && mounted) {
        // تحميل بيانات المستخدم
        await Provider.of<UserProvider>(context, listen: false).loadUser();
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await FirebaseService().signInWithGoogle();
      if (user != null && mounted) {
        // تحقق من وجود document للمستخدم
        final userDoc = await FirebaseService().firestore
            .collection('users')
            .doc(user.uid)
            .get();
        
        if (!userDoc.exists) {
          // إنشاء document جديد للمستخدم
          await _createUserDocument(user.uid, user.displayName ?? 'Player');
        }
        
        // تحميل بيانات المستخدم
        await Provider.of<UserProvider>(context, listen: false).loadUser();
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleFacebookLogin() async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    // Facebook login - coming soon
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          languageProvider.isRTL ? 'قريباً!' : 'Coming soon!',
        ),
      ),
    );
  }

  Future<void> _handleForgotPassword() async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final isRTL = languageProvider.isRTL;
    
    if (_emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isRTL ? 'أدخل البريد الإلكتروني أولاً' : 'Enter email first',
          ),
        ),
      );
      return;
    }

    try {
      await FirebaseService().resetPassword(_emailController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isRTL
                  ? 'تم إرسال رابط إعادة التعيين'
                  : 'Reset link sent to email',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _handleGuestMode() async {
    setState(() => _isLoading = true);

    try {
      final user = await FirebaseService().signInAnonymously();
      
      if (user != null && mounted) {
        // إنشاء document للضيف
        await _createUserDocument(user.uid, 'Guest');
        
        // تحميل بيانات المستخدم
        await Provider.of<UserProvider>(context, listen: false).loadUser();
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  /// إنشاء document جديد للمستخدم في Firestore
  Future<void> _createUserDocument(String uid, String username) async {
    final now = Timestamp.now();
    
    final userDoc = {
      'role': 'user', // الصلاحية الافتراضية
      'profile': {
        'username': username,
        'avatar': 'default',
        'level': 1,
        'created_at': now,
        'last_login': now,
        'total_score': 0,
      },
      'currency': {
        'coins': 500, // رصيد ترحيبي
        'diamonds': 10,
        'last_updated': now,
      },
      'energy': {
        'current_hearts': 5,
        'max_hearts': 5,
        'last_refill': now,
      },
      'progress': {
        'current_level': 1,
        'total_puzzles_solved': 0,
        'total_puzzles_attempted': 0,
        'current_streak': 0,
        'best_streak': 0,
      },
      'settings': {
        'language': 'ar',
        'notifications': true,
      },
    };

    await FirebaseService().firestore
        .collection('users')
        .doc(uid)
        .set(userDoc);

    print('✅ User document created: $uid');
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔘 SOCIAL BUTTON WIDGET
// ═══════════════════════════════════════════════════════════════

class _SocialButton extends StatelessWidget {
  final String icon;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            icon,
            style: GoogleFonts.roboto(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
