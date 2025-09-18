import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class BatteryImpactIndicator extends StatelessWidget {
  final Map<String, dynamic> batteryData;

  const BatteryImpactIndicator({
    Key? key,
    required this.batteryData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currentLevel = (batteryData['currentLevel'] as num).toDouble();
    final locationServiceUsage =
        (batteryData['locationServiceUsage'] as num).toDouble();
    final estimatedHours = (batteryData['estimatedHours'] as num).toDouble();
    final optimizationMode = batteryData['optimizationMode'] as String;
    final recommendations =
        (batteryData['recommendations'] as List).cast<String>();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(3.w),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'battery_std',
                color: _getBatteryColor(currentLevel),
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  'Battery Impact Monitor',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: _getOptimizationColor(optimizationMode)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(1.w),
                ),
                child: Text(
                  optimizationMode.toUpperCase(),
                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                    color: _getOptimizationColor(optimizationMode),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          // Battery Level and Usage
          Row(
            children: [
              Expanded(
                child: _buildBatteryCard(
                  'Current Level',
                  '${currentLevel.toInt()}%',
                  'battery_charging_full',
                  _getBatteryColor(currentLevel),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildBatteryCard(
                  'Location Usage',
                  '${locationServiceUsage.toStringAsFixed(1)}%',
                  'location_on',
                  AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          // Estimated Runtime
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primaryContainer
                  .withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2.w),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'schedule',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 5.w,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estimated Runtime',
                        style:
                            AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${estimatedHours.toStringAsFixed(1)} hours with current settings',
                        style: AppTheme.lightTheme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '${estimatedHours.toStringAsFixed(1)}h',
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.lightTheme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 3.h),
          // Battery Usage Breakdown
          _buildUsageBreakdown(),
          SizedBox(height: 3.h),
          // Optimization Recommendations
          if (recommendations.isNotEmpty) ...[
            Text(
              'Optimization Recommendations',
              style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            ...recommendations
                .map((recommendation) =>
                    _buildRecommendationItem(recommendation))
                .toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildBatteryCard(
      String title, String value, String iconName, Color color) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: color,
            size: 6.w,
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            title,
            style: AppTheme.lightTheme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildUsageBreakdown() {
    final List<Map<String, dynamic>> usageItems = [
      {
        'name': 'GPS Tracking',
        'percentage': 45.0,
        'color': AppTheme.lightTheme.colorScheme.primary,
        'icon': 'gps_fixed',
      },
      {
        'name': 'Network Communication',
        'percentage': 25.0,
        'color': AppTheme.warningLight,
        'icon': 'wifi',
      },
      {
        'name': 'Background Processing',
        'percentage': 20.0,
        'color': AppTheme.lightTheme.colorScheme.secondary,
        'icon': 'settings',
      },
      {
        'name': 'Screen & UI',
        'percentage': 10.0,
        'color': AppTheme.lightTheme.colorScheme.tertiary,
        'icon': 'phone_android',
      },
    ];

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Battery Usage Breakdown',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          ...usageItems.map((item) => _buildUsageItem(item)).toList(),
        ],
      ),
    );
  }

  Widget _buildUsageItem(Map<String, dynamic> item) {
    final percentage = item['percentage'] as double;
    final color = item['color'] as Color;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: Column(
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: item['icon'],
                color: color,
                size: 4.w,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  item['name'],
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
              ),
              Text(
                '${percentage.toInt()}%',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(String recommendation) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.tertiary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color:
              AppTheme.lightTheme.colorScheme.tertiary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: 'lightbulb',
            color: AppTheme.lightTheme.colorScheme.tertiary,
            size: 4.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              recommendation,
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Color _getBatteryColor(double level) {
    if (level > 60) return AppTheme.lightTheme.colorScheme.tertiary;
    if (level > 30) return AppTheme.warningLight;
    return AppTheme.errorLight;
  }

  Color _getOptimizationColor(String mode) {
    switch (mode.toLowerCase()) {
      case 'high_performance':
        return AppTheme.errorLight;
      case 'balanced':
        return AppTheme.warningLight;
      case 'battery_saver':
        return AppTheme.lightTheme.colorScheme.tertiary;
      default:
        return AppTheme.lightTheme.colorScheme.secondary;
    }
  }
}
