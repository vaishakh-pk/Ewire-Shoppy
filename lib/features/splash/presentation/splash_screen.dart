import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _minDisplayDuration = Duration(milliseconds: 2600);

  late AnimationController _ambientController;
  late AnimationController _entranceController;
  late AnimationController _exitController;

  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _glowPulse;
  late Animation<double> _brandFade;
  late Animation<Offset> _brandSlide;
  late Animation<double> _taglineFade;
  late Animation<double> _loaderFade;
  late Animation<double> _screenFade;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFF7F5FF),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    _ambientController = AnimationController(
      duration: const Duration(milliseconds: 4200),
      vsync: this,
    )..repeat(reverse: true);

    _entranceController = AnimationController(
      duration: const Duration(milliseconds: 1400),
      vsync: this,
    );

    _exitController = AnimationController(
      duration: const Duration(milliseconds: 450),
      vsync: this,
    );

    _logoFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
      ),
    );
    _glowPulse = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.2, 0.75, curve: Curves.easeOutCubic),
      ),
    );
    _brandFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.28, 0.62, curve: Curves.easeOut),
    );
    _brandSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.28, 0.62, curve: Curves.easeOutCubic),
      ),
    );
    _taglineFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.42, 0.72, curve: Curves.easeOut),
    );
    _loaderFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.58, 0.88, curve: Curves.easeOut),
    );
    _screenFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeInOut),
    );

    _runSequence();
  }

  Future<void> _runSequence() async {
    final startedAt = DateTime.now();

    await _entranceController.forward();

    final elapsed = DateTime.now().difference(startedAt);
    if (elapsed < _minDisplayDuration) {
      await Future.delayed(_minDisplayDuration - elapsed);
    }

    if (!mounted) return;

    await _exitController.forward();
    if (mounted) context.go('/home');
  }

  @override
  void dispose() {
    _ambientController.dispose();
    _entranceController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: FadeTransition(
        opacity: _screenFade,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _SplashAmbientBackground(
              ambientValue: _ambientController,
              isDark: isDark,
            ),
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  _SplashLogoHero(
                    logoFade: _logoFade,
                    logoScale: _logoScale,
                    glowPulse: _glowPulse,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 32),
                  _SplashBrandText(
                    brandFade: _brandFade,
                    brandSlide: _brandSlide,
                    taglineFade: _taglineFade,
                    isDark: isDark,
                  ),
                  const Spacer(flex: 4),
                  FadeTransition(
                    opacity: _loaderFade,
                    child: _SplashDotLoader(isDark: isDark),
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashAmbientBackground extends StatelessWidget {
  final Animation<double> ambientValue;
  final bool isDark;

  const _SplashAmbientBackground({
    required this.ambientValue,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return AnimatedBuilder(
      animation: ambientValue,
      builder: (context, child) {
        final t = ambientValue.value;
        final drift = math.sin(t * math.pi * 2) * 14;

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [
                      Color(0xFF0F0A1A),
                      Color(0xFF111827),
                      Color(0xFF1A1030),
                    ]
                  : const [
                      Color(0xFFF7F5FF),
                      Color(0xFFFFFFFF),
                      Color(0xFFF0F4FF),
                    ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: size.height * 0.08 + drift,
                left: -size.width * 0.18,
                child: _AmbientOrb(
                  diameter: size.width * 0.72,
                  color: AppColors.primary.withValues(alpha: isDark ? 0.22 : 0.14),
                ),
              ),
              Positioned(
                bottom: size.height * 0.12 - drift,
                right: -size.width * 0.22,
                child: _AmbientOrb(
                  diameter: size.width * 0.68,
                  color: AppColors.primaryLight.withValues(
                    alpha: isDark ? 0.16 : 0.10,
                  ),
                ),
              ),
              Positioned(
                top: size.height * 0.42,
                right: size.width * 0.08 + drift * 0.5,
                child: _AmbientOrb(
                  diameter: size.width * 0.28,
                  color: AppColors.accent.withValues(alpha: isDark ? 0.12 : 0.08),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  final double diameter;
  final Color color;

  const _AmbientOrb({required this.diameter, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

class _SplashLogoHero extends StatelessWidget {
  final Animation<double> logoFade;
  final Animation<double> logoScale;
  final Animation<double> glowPulse;
  final bool isDark;

  const _SplashLogoHero({
    required this.logoFade,
    required this.logoScale,
    required this.glowPulse,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([logoFade, logoScale, glowPulse]),
      builder: (context, child) {
        return FadeTransition(
          opacity: logoFade,
          child: ScaleTransition(
            scale: logoScale,
            child: SizedBox(
              width: 148,
              height: 148,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Transform.scale(
                    scale: glowPulse.value,
                    child: Container(
                      width: 132,
                      height: 132,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(
                              alpha: isDark ? 0.45 : 0.28,
                            ),
                            blurRadius: 48,
                            spreadRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withValues(
                          alpha: isDark ? 0.14 : 0.65,
                        ),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(
                            alpha: isDark ? 0.35 : 0.18,
                          ),
                          blurRadius: 28,
                          offset: const Offset(0, 14),
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.35 : 0.08,
                          ),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const AppLogo(
                      size: 120,
                      borderRadius: 30,
                      withShadow: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SplashBrandText extends StatelessWidget {
  final Animation<double> brandFade;
  final Animation<Offset> brandSlide;
  final Animation<double> taglineFade;
  final bool isDark;

  const _SplashBrandText({
    required this.brandFade,
    required this.brandSlide,
    required this.taglineFade,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Column(
      children: [
        SlideTransition(
          position: brandSlide,
          child: FadeTransition(
            opacity: brandFade,
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: GoogleFonts.poppins(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                  height: 1.1,
                ),
                children: [
                  TextSpan(
                    text: 'Ewire',
                    style: TextStyle(color: AppColors.primary),
                  ),
                  TextSpan(
                    text: ' Shoppy',
                    style: TextStyle(
                      color: primaryText,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FadeTransition(
          opacity: taglineFade,
          child: Text(
            AppConstants.appTagline.toUpperCase(),
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.4,
              color: secondaryText,
            ),
          ),
        ),
      ],
    );
  }
}

class _SplashDotLoader extends StatefulWidget {
  final bool isDark;

  const _SplashDotLoader({required this.isDark});

  @override
  State<_SplashDotLoader> createState() => _SplashDotLoaderState();
}

class _SplashDotLoaderState extends State<_SplashDotLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dotColor = widget.isDark
        ? AppColors.primaryLight
        : AppColors.primary;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            final phase = (_controller.value + index * 0.2) % 1.0;
            final scale = 0.55 + (math.sin(phase * math.pi * 2) + 1) * 0.225;

            return Padding(
              padding: EdgeInsets.only(left: index == 0 ? 0 : 10),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor.withValues(alpha: 0.35 + scale * 0.45),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
