import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NetworkStatusWidget extends StatelessWidget {
  final String activeProtocol;
  final String signalStrength;
  final bool batteryOptimized;
  final VoidCallback onTap;

  const NetworkStatusWidget({
    Key? key,
    required this.activeProtocol,
    required this.signalStrength,
    required this.batteryOptimized,
    required this.onTap,
  }) : super(key: key);

  Color _getSignalColor(String strength) {
    switch (strength.toLowerCase()) {
      case 'excellent':
        return AppTheme.lightTheme.colorScheme.tertiary;
      case 'good':
        return AppTheme.lightTheme.colorScheme.tertiary;
      case 'fair':
        return AppTheme.warningLight;
      case 'poor':
        return AppTheme.errorLight;
      default:
        return AppTheme.lightTheme.colorScheme.outline;
    }
  }

  String _getProtocolIcon(String protocol) {
    switch (protocol.toLowerCase()) {
      case 'mqtt':
        return 'wifi';
      case 'coap':
        return 'router';
      case 'sms':
        return 'sms';
      default:
        return 'signal_cellular_alt';
    }
  }

  int _getSignalBars(String strength) {
    switch (strength.toLowerCase()) {
      case 'excellent':
        return 4;
      case 'good':
        return 3;
      case 'fair':
        return 2;
      case 'poor':
        return 1;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.lightTheme.colorScheme.shadow,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Protocol Status
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: _getProtocolIcon(activeProtocol),
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
            ),
            SizedBox(width: 3.w),

            // Protocol Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        activeProtocol.toUpperCase(),
                        style:
                            AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 2.w, vertical: 0.5.h),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.tertiary
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Active',
                          style: AppTheme.lightTheme.textTheme.labelSmall
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.tertiary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Row(
                    children: [
                      Text(
                        'Signal: $signalStrength',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: _getSignalColor(signalStrength),
                        ),
                      ),
                      SizedBox(width: 2.w),
                      _buildSignalBars(),
                    ],
                  ),
                ],
              ),
            ),

            // Battery Status
            Column(
              children: [
                CustomIconWidget(
                  iconName: batteryOptimized
                      ? 'battery_charging_full'
                      : 'battery_alert',
                  color: batteryOptimized
                      ? AppTheme.lightTheme.colorScheme.tertiary
                      : AppTheme.warningLight,
                  size: 20,
                ),
                SizedBox(height: 0.5.h),
                Text(
                  batteryOptimized ? 'Optimized' : 'Standard',
                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                    color: batteryOptimized
                        ? AppTheme.lightTheme.colorScheme.tertiary
                        : AppTheme.warningLight,
                  ),
                ),
              ],
            ),

            SizedBox(width: 2.w),
            CustomIconWidget(
              iconName: 'chevron_right',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignalBars() {
    final int activeBars = _getSignalBars(signalStrength);

    return Row(
      children: List.generate(4, (index) {
        return Container(
          width: 1.w,
          height: (index + 1) * 0.5.h + 0.5.h,
          margin: EdgeInsets.only(right: 0.5.w),
          decoration: BoxDecoration(
            color: index < activeBars
                ? _getSignalColor(signalStrength)
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(1),
          ),
        );
      }),
    );
  }
}
