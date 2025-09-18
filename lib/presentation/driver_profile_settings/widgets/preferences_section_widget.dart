import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class PreferencesSectionWidget extends StatelessWidget {
  final double locationInterval;
  final bool batteryOptimization;
  final bool dataUsageControl;
  final Function(double) onLocationIntervalChanged;
  final Function(bool) onBatteryOptimizationChanged;
  final Function(bool) onDataUsageControlChanged;

  const PreferencesSectionWidget({
    Key? key,
    required this.locationInterval,
    required this.batteryOptimization,
    required this.dataUsageControl,
    required this.onLocationIntervalChanged,
    required this.onBatteryOptimizationChanged,
    required this.onDataUsageControlChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(3.w),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'settings',
                color: AppTheme.lightTheme.primaryColor,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Text(
                'Preferences',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Location Broadcast Interval',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 1.h),
              Row(
                children: [
                  Text(
                    '15s',
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                  ),
                  Expanded(
                    child: Slider(
                      value: locationInterval,
                      min: 15.0,
                      max: 30.0,
                      divisions: 3,
                      label: '${locationInterval.toInt()}s',
                      onChanged: onLocationIntervalChanged,
                    ),
                  ),
                  Text(
                    '30s',
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                  ),
                ],
              ),
              Text(
                'Current: ${locationInterval.toInt()} seconds',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildSwitchTile(
            'Battery Optimization',
            'Reduce location accuracy to save battery',
            batteryOptimization,
            onBatteryOptimizationChanged,
            Icons.battery_saver_outlined,
          ),
          SizedBox(height: 2.h),
          _buildSwitchTile(
            'Data Usage Control',
            'Limit background data usage',
            dataUsageControl,
            onDataUsageControlChanged,
            Icons.data_usage_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
    IconData icon,
  ) {
    return Row(
      children: [
        CustomIconWidget(
          iconName: icon.toString().split('.').last,
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          size: 5.w,
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                subtitle,
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
