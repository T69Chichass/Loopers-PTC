import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class NotificationPreferencesWidget extends StatelessWidget {
  final bool tripAlerts;
  final bool earningsUpdates;
  final bool promotionalMessages;
  final Function(bool) onTripAlertsChanged;
  final Function(bool) onEarningsUpdatesChanged;
  final Function(bool) onPromotionalMessagesChanged;

  const NotificationPreferencesWidget({
    Key? key,
    required this.tripAlerts,
    required this.earningsUpdates,
    required this.promotionalMessages,
    required this.onTripAlertsChanged,
    required this.onEarningsUpdatesChanged,
    required this.onPromotionalMessagesChanged,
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
                iconName: 'notifications',
                color: AppTheme.lightTheme.primaryColor,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Text(
                'Notification Preferences',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildSwitchTile(
            'Trip Alerts',
            'Get notified about new trip requests and updates',
            tripAlerts,
            onTripAlertsChanged,
            Icons.trip_origin_outlined,
          ),
          SizedBox(height: 2.h),
          _buildSwitchTile(
            'Earnings Updates',
            'Receive daily and weekly earnings summaries',
            earningsUpdates,
            onEarningsUpdatesChanged,
            Icons.attach_money_outlined,
          ),
          SizedBox(height: 2.h),
          _buildSwitchTile(
            'Promotional Messages',
            'Get updates about bonuses and special offers',
            promotionalMessages,
            onPromotionalMessagesChanged,
            Icons.local_offer_outlined,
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
