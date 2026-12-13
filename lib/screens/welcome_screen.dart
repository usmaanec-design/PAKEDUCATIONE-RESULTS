import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../config.dart';
import '../screens/settings_screen.dart';
import '../widgets/animated_pakistan_flag.dart';
import '../widgets/app_logo_circle.dart';

const _green = Color(0xFF0B5D3B);
const _deepGreen = Color(0xFF01411C);
const _amber = Color(0xFFF2A900);

/// One-time animated onboarding & app demo screen shown to first-time users,
/// featuring a full-circle app logo, waving Pakistani flag, 3 feature demo
/// slides, and an interactive "Drag to Get Started" slider.
class WelcomeScreen extends StatefulWidget {
  final WidgetBuilder homeBuilder;
  const WelcomeScreen({super.key, required this.homeBuilder});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _pulseController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await AppSettingsController.setHasSeenWelcome(true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => widget.homeBuilder(context),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_deepGreen, _green, Color(0xFF147D55)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar with animated flag + Skip
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      const AnimatedPakistanFlag(width: 50, height: 32),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Pakistan Students App',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ]),
                    TextButton(
                      onPressed: _finishOnboarding,
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Swipeable App Demo Slides
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  children: [
                    _buildSlide1Welcome(),
                    _buildSlide2BoardsAndAlerts(),
                    _buildSlide3StudyAndSolve(),
                  ],
                ),
              ),

              // Page Indicator Dots + Next hint
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final active = i == _currentPage;
                  return GestureDetector(
                    onTap: () => _pageController.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 28 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? _amber
                            : Colors.white.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 18),

              // Interactive "Drag to Get Started" Slider
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
                child: _DragToStartSlider(
                  onCompleted: _finishOnboarding,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlide1Welcome() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (_, child) {
              final scale = 1.0 + (_pulseController.value * 0.05);
              final glow = 0.20 + (_pulseController.value * 0.22);
              return Transform.scale(
                scale: scale,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _amber.withValues(alpha: glow * 0.45),
                    boxShadow: [
                      BoxShadow(
                        color: _amber.withValues(alpha: glow),
                        blurRadius: 34,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: child,
                ),
              );
            },
            child: const AppLogoCircle(
              size: 126,
              borderWidth: 3.5,
              showShadow: true,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Welcome to\n${AppConfig.appName}',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Your complete study & exam companion for Matric (9–10) and Inter (11–12) students across all Pakistani education boards.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _featureChip(Icons.verified, '29 Official Boards'),
              _featureChip(Icons.bolt, 'Fast Results'),
              _featureChip(Icons.auto_stories, 'Past Papers'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlide2BoardsAndAlerts() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _miniLogoTile('assets/logos/bise_rawalpindi.png', 'Rawalpindi'),
                    _miniLogoTile('assets/logos/bise_lahore.png', 'Lahore'),
                    _miniLogoTile('assets/logos/bise_multan.png', 'Multan'),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(children: [
                    Icon(Icons.campaign_rounded, color: _amber, size: 22),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Live Board Alerts, Official Results & Inbuilt Browser',
                        style: TextStyle(
                          color: _deepGreen,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'All Boards & Live Alerts',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Punjab, Federal, Sindh, KPK, Balochistan, AJK & GB — check official results, date sheets, and past papers inside the app.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlide3StudyAndSolve() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                _demoRow(Icons.lightbulb, '30+ Offline Solved Questions',
                    'Math, Physics, Chemistry, Biology & English'),
                const SizedBox(height: 12),
                _demoRow(Icons.volume_up, 'Voice Listen Mode (TTS)',
                    'Listen to questions & step-by-step solutions'),
                const SizedBox(height: 12),
                _demoRow(Icons.dark_mode, 'Dark Mode & Bookmarks',
                    'Save your favorite boards for 1-tap access'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Study Smarter, Score Higher',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Drag the slider below to open your dashboard and start preparing for your board exams!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniLogoTile(String asset, String label) => Column(
        children: [
          Container(
            width: 58,
            height: 58,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: _amber, width: 2),
            ),
            child: ClipOval(
              child: Image.asset(
                asset,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.school, color: _green),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
                color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ],
      );

  Widget _demoRow(IconData icon, String title, String subtitle) => Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _amber.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: _amber, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
                Text(subtitle,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ],
      );

  Widget _featureChip(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: _amber, size: 15),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ]),
      );
}

class _DragToStartSlider extends StatefulWidget {
  final VoidCallback onCompleted;
  const _DragToStartSlider({required this.onCompleted});

  @override
  State<_DragToStartSlider> createState() => _DragToStartSliderState();
}

class _DragToStartSliderState extends State<_DragToStartSlider>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;
  double _dragX = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const height = 62.0;
    const thumbSize = 52.0;
    const padding = 5.0;

    return LayoutBuilder(builder: (context, constraints) {
      final maxDrag = math.max(1.0, constraints.maxWidth - thumbSize - padding * 2);
      final progress = (_dragX / maxDrag).clamp(0.0, 1.0);

      return Container(
        height: height,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            // Dynamic gold progress fill
            AnimatedContainer(
              duration: const Duration(milliseconds: 60),
              width: _dragX + thumbSize + padding,
              height: height,
              decoration: BoxDecoration(
                color: _amber.withValues(alpha: 0.25 + progress * 0.45),
                borderRadius: BorderRadius.circular(40),
              ),
            ),

            // Animated label with moving chevron hint
            Center(
              child: Opacity(
                opacity: (1.0 - progress * 1.4).clamp(0.0, 1.0),
                child: AnimatedBuilder(
                  animation: _shimmerController,
                  builder: (_, __) {
                    final shift = math.sin(_shimmerController.value * 2 * math.pi) * 4;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(width: 34),
                        const Text(
                          'Drag to Get Started',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Transform.translate(
                          offset: Offset(shift, 0),
                          child: const Icon(
                            Icons.double_arrow_rounded,
                            color: _amber,
                            size: 20,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            // Draggable Thumb
            Positioned(
              left: padding + _dragX,
              child: MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    if (_completed) return;
                    setState(() {
                      _dragX = (_dragX + details.delta.dx).clamp(0.0, maxDrag);
                    });
                  },
                  onHorizontalDragEnd: (_) {
                    if (_completed) return;
                    if (_dragX >= maxDrag * 0.72) {
                      setState(() {
                        _dragX = maxDrag;
                        _completed = true;
                      });
                      widget.onCompleted();
                    } else {
                      setState(() => _dragX = 0);
                    }
                  },
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFCA3A), _amber],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      _completed
                          ? Icons.check_rounded
                          : Icons.arrow_forward_rounded,
                      color: _deepGreen,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
