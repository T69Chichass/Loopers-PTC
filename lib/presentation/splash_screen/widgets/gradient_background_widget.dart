import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class GradientBackgroundWidget extends StatelessWidget {
  final Widget child;

  const GradientBackgroundWidget({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.lightTheme.primaryColor,
            AppTheme.lightTheme.primaryColor.withValues(alpha: 0.8),
            AppTheme.lightTheme.colorScheme.secondary.withValues(alpha: 0.6),
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Decorative elements
          Positioned(
            top: -10.h,
            right: -15.w,
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -5.h,
            left: -10.w,
            child: Container(
              width: 30.w,
              height: 30.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          // Route pattern overlay
          Positioned(
            top: 15.h,
            left: 10.w,
            child: CustomIconWidget(
              iconName: 'route',
              color: Colors.white.withValues(alpha: 0.1),
              size: 8.w,
            ),
          ),
          Positioned(
            bottom: 20.h,
            right: 15.w,
            child: CustomIconWidget(
              iconName: 'navigation',
              color: Colors.white.withValues(alpha: 0.08),
              size: 6.w,
            ),
          ),
          child,
        ],
      ),
    );
  }
}
