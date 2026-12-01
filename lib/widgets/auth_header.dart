import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_logo.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppLogo(width: 100),
        const SizedBox(height: 18),
        Text(title, textAlign: TextAlign.center, style: AppTextStyles.title()),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 1.4,
            color: AppColors.ink.withValues(alpha: 0.65),
          ),
        ),
      ],
    );
  }
}
