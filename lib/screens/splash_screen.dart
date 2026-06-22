import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state.dart';
import '../core/state/app_state_provider.dart';
import 'auth_screen.dart';
import 'onboarding_screen.dart';
import '../navigation/app_navigation_shell.dart';
import 'dart:math' as math;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;

  late AnimationController _floatingController;
  AppState? _appState;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack));
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeIn));

    _floatingController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);

    _logoController.forward();

    // Navigate after 4.5 seconds
    Future.delayed(const Duration(milliseconds: 4500), () {
      if (mounted && _appState != null) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => 
              _appState!.isAuthenticated 
                ? (_appState!.isOnboarded ? const AppNavigationShell() : const OnboardingScreen()) 
                : const AuthScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _appState ??= AppStateProvider.of(context);
  }

  @override
  void dispose() {
    _logoController.dispose();
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Subtle App Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.card, AppColors.background], 
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          
          // Floating Food Icons - using app's secondary/primary colors with low opacity
          _buildFloatingIcon(FontAwesomeIcons.bowlRice, top: 100, left: 40, delay: 0.0, size: 40, color: AppColors.secondary.withOpacity(0.15)),
          _buildFloatingIcon(FontAwesomeIcons.wheatAwn, top: 180, right: 50, delay: 0.5, size: 45, color: AppColors.warning.withOpacity(0.15)),
          _buildFloatingIcon(FontAwesomeIcons.pepperHot, bottom: 150, left: 60, delay: 0.2, size: 35, color: AppColors.danger.withOpacity(0.15)),
          _buildFloatingIcon(FontAwesomeIcons.leaf, bottom: 200, right: 40, delay: 0.7, size: 30, color: AppColors.success.withOpacity(0.15)),
          _buildFloatingIcon(FontAwesomeIcons.bowlFood, top: 350, left: -20, delay: 0.4, size: 50, color: AppColors.primary.withOpacity(0.1)),
          _buildFloatingIcon(FontAwesomeIcons.carrot, top: 450, right: -10, delay: 0.8, size: 40, color: AppColors.warning.withOpacity(0.15)),

          // Center Logo
          Center(
            child: AnimatedBuilder(
              animation: _logoController,
              builder: (context, child) {
                return Opacity(
                  opacity: _logoOpacity.value,
                  child: Transform.scale(
                    scale: _logoScale.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.secondary.withOpacity(0.2),
                                blurRadius: 40,
                                spreadRadius: 10,
                                offset: const Offset(0, 10),
                              )
                            ],
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: 220,
                              height: 220,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Powered By Text
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _logoController,
              builder: (context, child) {
                return Opacity(
                  opacity: _logoOpacity.value,
                  child: Center(
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        text: 'Powered by\n',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                        children: const [
                          TextSpan(
                            text: 'Herambh Software Technologies and Solutions',
                            style: TextStyle(
                              color: Color(0xFF4BE277),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingIcon(IconData icon, {double? top, double? bottom, double? left, double? right, required double delay, required double size, required Color color}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: AnimatedBuilder(
        animation: _floatingController,
        builder: (context, child) {
          // Sine wave for floating effect
          final value = math.sin((_floatingController.value * 2 * math.pi) + (delay * math.pi * 2));
          return Transform.translate(
            offset: Offset(0, value * 15),
            child: Transform.rotate(
              angle: value * 0.1,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: size, color: color),
              ),
            ),
          );
        },
      ),
    );
  }
}
