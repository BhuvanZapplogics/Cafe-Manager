import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class OnboardingPage extends StatelessWidget {
  final OnboardingPageData data;

  const OnboardingPage({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon container with enhanced design
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: data.gradient ?? [data.color, data.color.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: data.color.withOpacity(0.5),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                  spreadRadius: 3,
                ),
                BoxShadow(
                  color: data.color.withOpacity(0.3),
                  blurRadius: 50,
                  offset: const Offset(0, 25),
                ),
              ],
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: Colors.white.withOpacity(0.4),
                  width: 3,
                ),
              ),
              child: Icon(
                data.icon,
                size: 80,
                color: Colors.white,
              ),
            ),
          ),
          
          const SizedBox(height: 48),
          
          // Title with enhanced styling
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              data.title,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Description with enhanced styling
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              data.description,
              style: TextStyle(
                fontSize: 18,
                color: AppColors.textPrimary.withOpacity(0.8),
                height: 1.6,
                letterSpacing: 0.2,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingPageData {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final List<Color>? gradient;

  OnboardingPageData({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    this.gradient,
  });
}
