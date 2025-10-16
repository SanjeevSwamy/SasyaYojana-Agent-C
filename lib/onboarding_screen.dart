import 'dart:math';

import 'package:farmy/input_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../crop_predictor.dart';

// Professional page data structure
class _PageData {
  final IconData icon;
  final String title;
  final String body;
  final Color color;
  final Color gradientEnd;
  const _PageData(this.icon, this.title, this.body, this.color, this.gradientEnd);
}

class OnboardingScreen extends StatefulWidget {
  final CropPredictor predictor;
  const OnboardingScreen({Key? key, required this.predictor}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  int _currentPage = 0;
  final PageController _pageController = PageController();
  late AnimationController _pulseController;
  late AnimationController _bounceController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _bounceAnimation;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _waveController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _bounceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );
    
    _waveAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _bounceController.dispose();
    _waveController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // 🔥 MATCHING INDIGO → CREAMY BUTTER COLORS!
  final List<_PageData> _pages = [
    _PageData(
      Icons.agriculture_rounded, 
      'Maximize Your Yield', 
      "Advanced AI analyzes soil, weather, and market data to optimize crop selection and increase productivity.",
      const Color(0xFF3F37C9), // Deep Indigo
      const Color(0xFFF1C453), // Creamy Butter Gold
    ),
    _PageData(
      Icons.trending_up_rounded, 
      'Precision Forecasting', 
      "Accurate yield predictions enable better planning, resource allocation, and risk management for sustainable farming.",
      const Color(0xFF5A67D8), // Lush Indigo
      const Color(0xFFF6AD55), // Warm Butter
    ),
    _PageData(
      Icons.security_rounded, 
      'Complete Data Privacy', 
      "All processing occurs offline on your device. Your farm data remains secure and confidential.",
      const Color(0xFF4C51BF), // Royal Indigo
      const Color(0xFFED8936), // Golden Butter
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          children: [
            // 🔥 SICKASS GRADIENT WITH WAVE ANIMATION
            AnimatedBuilder(
              animation: Listenable.merge([_pulseAnimation, _waveAnimation]),
              builder: (context, child) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _pages[_currentPage].color,
                        _pages[_currentPage].gradientEnd,
                      ],
                    ),
                  ),
                );
              },
            ),
            
            // 🔥 PAGEVIEW WITH SCALE + PARALLAX + BOUNCE
            PageView.builder(
              controller: _pageController,
              itemCount: _pages.length,
              onPageChanged: (i) {
                setState(() => _currentPage = i);
                _bounceController.forward().then((_) => _bounceController.reverse());
              },
              itemBuilder: (context, index) {
                return AnimatedBuilder(
                  animation: Listenable.merge([_pageController, _pulseAnimation, _bounceAnimation]),
                  builder: (context, child) {
                    double pageValue = _pageController.position.haveDimensions 
                        ? _pageController.page! : 0.0;
                    double progress = (pageValue - index).clamp(-1.0, 1.0);
                    double scale = 0.8 + (1 - progress.abs()) * 0.2;
                    double opacity = (1 - progress.abs()).clamp(0.0, 1.0);
                    double bounceScale = _bounceAnimation.value * 0.05;

                    return Transform.scale(
                      scale: scale * (1 + bounceScale),
                      child: Opacity(
                        opacity: opacity,
                        child: Transform.translate(
                          offset: Offset(progress * -120, 0),
                          child: _buildPage(_pages[index]),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            
            // 🔥 BOTTOM CONTROLS - GLOWING + PULSING
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // 🔥 WAVE ANIMATION DOTS
                    AnimatedBuilder(
                      animation: _waveAnimation,
                      builder: (context, child) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_pages.length, (i) {
                            double waveOffset = sin(_waveAnimation.value * 2 * 3.14 + i) * 0.5;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              height: 10 + waveOffset,
                              width: i == _currentPage ? 32 : 10,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withOpacity(i == _currentPage ? 1.0 : 0.3),
                                    Colors.white.withOpacity(i == _currentPage ? 0.6 : 0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(5),
                                boxShadow: i == _currentPage 
                                    ? [BoxShadow(color: Colors.white.withOpacity(0.4), blurRadius: 12, spreadRadius: 2)]
                                    : null,
                              ),
                            );
                          }),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    
                    // 🔥 HERO BUTTON WITH PULSE + BOUNCE
                    AnimatedBuilder(
                      animation: Listenable.merge([_pulseAnimation, _bounceAnimation]),
                      builder: (context, child) {
                        return SizedBox(
                          width: double.infinity,
                          height: 60 * _pulseAnimation.value,
                          child: CupertinoButton.filled(
                            borderRadius: BorderRadius.circular(30),
                            padding: EdgeInsets.zero,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: Icon(
                                    _currentPage == _pages.length - 1 
                                        ? Icons.rocket_launch_rounded 
                                        : Icons.arrow_forward_rounded,
                                    key: ValueKey(_currentPage),
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  _currentPage == _pages.length - 1 ? 'Begin Farming Analysis' : 'Continue',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            onPressed: () => _handleNavigation(context),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNavigation(BuildContext context) {
    if (_currentPage < _pages.length - 1) {
      HapticFeedback.lightImpact();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    } else {
      HapticFeedback.heavyImpact();
      Navigator.of(context).pushReplacement(
        CupertinoPageRoute(
          builder: (context) => InputScreen(predictor: widget.predictor),
        ),
      );
    }
  }

  // 🔥 SICKASS PAGE BUILDER WITH MULTI-ANIMATIONS
  Widget _buildPage(_PageData data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 🔥 ICON WITH PULSE + SPIN ON ENTER
          AnimatedBuilder(
            animation: Listenable.merge([_pulseAnimation, _bounceAnimation]),
            builder: (context, child) => Transform.scale(
              scale: _pulseAnimation.value * (1 + _bounceAnimation.value * 0.1),
              child: Transform.rotate(
                angle: _bounceAnimation.value * 0.1,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    data.icon, 
                    size: 120, 
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
          
          // 🔥 TITLE WITH BOUNCE
          AnimatedBuilder(
            animation: _bounceAnimation,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, -20 * (1 - _bounceAnimation.value)),
              child: Text(
                data.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.2,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // 🔥 BODY WITH WAVE EFFECT
          AnimatedBuilder(
            animation: _waveAnimation,
            builder: (context, child) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Transform.translate(
                offset: Offset(0, sin(_waveAnimation.value * 2 * 3.14) * 2),
                child: Text(
                  data.body,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white.withOpacity(0.95),
                    height: 1.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}