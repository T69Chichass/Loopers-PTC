import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ConnectivityStatusWidget extends StatelessWidget {
  final bool isConnected;
  final String connectionType;

  const ConnectivityStatusWidget({
    Key? key,
    required this.isConnected,
    required this.connectionType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isConnected) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      color: AppTheme.lightTheme.colorScheme.error,
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            CustomIconWidget(
              iconName: 'wifi_off',
              color: Colors.white,
              size: 4.w,
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: Text(
                'No internet connection. Using cached data.',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
