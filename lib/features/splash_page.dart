import 'dart:math' as math;
import 'package:flutter/material.dart';

class SplashPage extends StatefulWidget {
  final WidgetBuilder nextPageBuilder;
  final Duration holdDuration;

  const SplashPage({
    super.key,
    required this.nextPageBuilder,
    this.holdDuration = const Duration(milliseconds: 150),
  });

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  static const _logoAsset = 'assets/logo_nomnom.png';
  static const _brownColor = Color(0xFF5C2818);
  static const _primaryColor = Color(0xFFE66A3C);

  late final AnimationController _intro;
  late final AnimationController _exit;
  late final AnimationController _loop;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _taglineFade;
  late final Animation<Offset> _taglineSlide;

  late final Animation<double> _exitScale;
  late final Animation<double> _exitLogoFade;
  late final Animation<double> _exitTextFade;

  bool _precached = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    _exit = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _loop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();

    _logoFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _taglineFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.4, 0.85, curve: Curves.easeOut),
    );

    _taglineSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.4, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _exitScale = Tween<double>(begin: 1.0, end: 4.5).animate(
      CurvedAnimation(parent: _exit, curve: Curves.easeInCubic),
    );

    _exitLogoFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _exit,
        curve: const Interval(0.25, 1.0, curve: Curves.easeIn),
      ),
    );

    _exitTextFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _exit,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );

    _run();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      precacheImage(const AssetImage(_logoAsset), context);
    }
  }

  Future<void> _run() async {
    await _intro.forward();
    if (!mounted) return;

    if (widget.holdDuration > Duration.zero) {
      await Future.delayed(widget.holdDuration);
      if (!mounted) return;
    }

    _exit.forward();
    await Future.delayed(const Duration(milliseconds: 140));
    if (!mounted) return;

    _goNext();
  }

  void _goNext() {
    if (_navigated || !mounted) return;
    _navigated = true;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (context, animation, secondaryAnimation) =>
            widget.nextPageBuilder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _intro.dispose();
    _exit.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final logoSize = math.min(screenWidth * 0.72, 300.0);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF4E5),
      body: SafeArea(
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(flex: 3),
              RepaintBoundary(
                child: FadeTransition(
                  opacity: _exitLogoFade,
                  child: ScaleTransition(
                    scale: _exitScale,
                    child: FadeTransition(
                      opacity: _logoFade,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: Image.asset(
                          _logoAsset,
                          width: logoSize,
                          height: logoSize,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return SizedBox(
                              width: logoSize,
                              height: logoSize,
                              child: const Icon(
                                Icons.restaurant_menu_rounded,
                                size: 110,
                                color: _primaryColor,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              FadeTransition(
                opacity: _exitTextFade,
                child: SlideTransition(
                  position: _taglineSlide,
                  child: FadeTransition(
                    opacity: _taglineFade,
                    child: const Text(
                      'Masak jadi lebih mudah',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                        color: _brownColor,
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(flex: 2),
              FadeTransition(
                opacity: _exitTextFade,
                child: FadeTransition(
                  opacity: _taglineFade,
                  child: _LoadingDots(controller: _loop, color: _primaryColor),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingDots extends StatelessWidget {
  final Animation<double> controller;
  final Color color;

  const _LoadingDots({required this.controller, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final phase = (controller.value + i * 0.2) % 1.0;
            final pulse = math.sin(phase * math.pi);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Opacity(
                opacity: 0.35 + 0.65 * pulse,
                child: Transform.scale(
                  scale: 0.65 + 0.35 * pulse,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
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