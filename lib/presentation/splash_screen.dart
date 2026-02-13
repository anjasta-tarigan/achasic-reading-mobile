import 'dart:async';

import 'package:flutter/material.dart';
import 'package:reading_apps/core/colors.dart';
import 'package:reading_apps/core/constants.dart';
import 'package:reading_apps/presentation/cosmic_painter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({required this.onComplete, super.key});

  final VoidCallback onComplete;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _twinkleController;
  Timer? _exitTimer;

  @override
  void initState() {
    super.initState();
    _twinkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _exitTimer = Timer(
      const Duration(milliseconds: kSplashDurationMs),
      widget.onComplete,
    );
  }

  @override
  void dispose() {
    _exitTimer?.cancel();
    _twinkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepNavy,
      body: AnimatedBuilder(
        animation: _twinkleController,
        builder: (context, child) {
          return Stack(
            children: [
              CustomPaint(
                painter: CosmicPainter(twinkle: _twinkleController.value),
                size: MediaQuery.sizeOf(context),
              ),
              Center(child: _buildBrandContent()),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBrandContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.stellarCyan.withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset('assets/images/app_logo.png', fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          kAppName,
          style: TextStyle(
            color: AppColors.starWhite,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Baca komik favoritmu',
          style: TextStyle(
            color: AppColors.starWhite.withValues(alpha: 0.6),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 32),
        const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.stellarCyan),
          ),
        ),
      ],
    );
  }
}
