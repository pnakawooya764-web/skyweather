import 'dart:async';
import 'package:flutter/material.dart';

import 'onboarding_screen.dart';
import 'home_screen.dart';
import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Move to the first onboarding screen after 3 seconds
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        final destination = AuthService().currentUser == null
            ? const OnboardingScreen()
            : const HomeScreen();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => destination),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        // Figma blue gradient background
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF111B8F), Color(0xFF164DB4), Color(0xFF1767C8)],
          ),
        ),

        child: Stack(
          children: [
            // ==========================================
            // TOP RIGHT DECORATIVE CLOUD
            // ==========================================
            Positioned(
              top: 55,
              right: -35,
              child: _decorativeCloud(width: 155, height: 70),
            ),

            // ==========================================
            // LEFT DECORATIVE CLOUD
            // ==========================================
            Positioned(
              left: -65,
              top: 365,
              child: _decorativeCloud(width: 155, height: 70),
            ),

            // ==========================================
            // BOTTOM RIGHT DECORATIVE CLOUD
            // ==========================================
            Positioned(
              right: -65,
              bottom: 135,
              child: _decorativeCloud(width: 170, height: 75),
            ),

            // ==========================================
            // MAIN LOGO AND TEXT
            // ==========================================
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // --------------------------------------
                  // SUN + CLOUD LOGO
                  // --------------------------------------
                  SizedBox(
                    width: 90,
                    height: 75,
                    child: Stack(
                      children: [
                        // Sun
                        Positioned(
                          top: 0,
                          left: 34,
                          child: Container(
                            width: 27,
                            height: 27,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFA726),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),

                        // Main cloud
                        Positioned(
                          left: 12,
                          top: 25,
                          child: Container(
                            width: 66,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),

                        // Cloud left bump
                        Positioned(
                          left: 20,
                          top: 17,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),

                        // Cloud right bump
                        Positioned(
                          left: 43,
                          top: 20,
                          child: Container(
                            width: 27,
                            height: 27,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // --------------------------------------
                  // SKY WEATHER
                  // --------------------------------------
                  const Text(
                    'SKY WEATHER',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 7),

                  // --------------------------------------
                  // SUBTITLE
                  // --------------------------------------
                  const Text(
                    'YOUR DAILY WEATHER COMPANION',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 8,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),

            // ==========================================
            // BOTTOM WHITE BAR FROM FIGMA
            // ==========================================
            Positioned(
              bottom: 18,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 38,
                  height: 3,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================
  // DECORATIVE CLOUD FUNCTION
  // ==============================================
  static Widget _decorativeCloud({
    required double width,
    required double height,
  }) {
    return Opacity(
      opacity: 0.10,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(50),
        ),
      ),
    );
  }
}
