import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';

class OnboardingTutorial extends StatefulWidget {
  final Widget child;
  final String tutorialKey;
  final List<TutorialStep> steps;

  const OnboardingTutorial({
    super.key,
    required this.child,
    required this.tutorialKey,
    required this.steps,
  });

  @override
  State<OnboardingTutorial> createState() => _OnboardingTutorialState();
}

class _OnboardingTutorialState extends State<OnboardingTutorial> {
  bool _isVisible = false;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _checkTutorialStatus();
  }

  Future<void> _checkTutorialStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final shown = prefs.getBool('tutorial_${widget.tutorialKey}') ?? false;
    if (!shown) {
      if (mounted) setState(() => _isVisible = true);
    }
  }

  Future<void> _completeTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('tutorial_${widget.tutorialKey}', true);
    if (mounted) setState(() => _isVisible = false);
  }

  void _nextStep() {
    if (_currentStep < widget.steps.length - 1) {
      setState(() => _currentStep++);
    } else {
      _completeTutorial();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_isVisible)
          Positioned.fill(
            child: GestureDetector(
              onTap: _nextStep,
              child: Container(
                color: Colors.black.withOpacity(0.7),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(widget.steps[_currentStep].icon, size: 80, color: Colors.amber)
                            .animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                        const SizedBox(height: 24),
                        Text(
                          widget.steps[_currentStep].title,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ).animate().fadeIn(delay: 200.ms),
                        const SizedBox(height: 12),
                        Text(
                          widget.steps[_currentStep].description,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(
                            fontSize: 18,
                            color: Colors.white70,
                          ),
                        ).animate().fadeIn(delay: 400.ms),
                        const SizedBox(height: 48),
                        Text(
                          'اضغط للمتابعة...',
                          style: GoogleFonts.cairo(color: Colors.amber, fontWeight: FontWeight.bold),
                        ).animate(onPlay: (c) => c.repeat(reverse: true)).fadeOut(duration: 1.seconds),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ).animate().fadeIn(),
      ],
    );
  }
}

class TutorialStep {
  final String title;
  final String description;
  final IconData icon;

  TutorialStep({
    required this.title,
    required this.description,
    required this.icon,
  });
}
