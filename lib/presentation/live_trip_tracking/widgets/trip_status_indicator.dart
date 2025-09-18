import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TripStatusIndicator extends StatelessWidget {
  final String status;
  final String estimatedTime;

  const TripStatusIndicator({
    Key? key,
    required this.status,
    required this.estimatedTime,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: _getStatusColor().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _getStatusColor(),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomIconWidget(
            iconName: _getStatusIcon(),
            color: _getStatusColor(),
            size: 16,
          ),
          SizedBox(width: 2.w),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  status,
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: _getStatusColor(),
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (estimatedTime.isNotEmpty)
                  Text(
                    'ETA: $estimatedTime',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: _getStatusColor(),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'en route to pickup':
        return AppTheme.lightTheme.colorScheme.primary;
      case 'arrived at pickup':
        return AppTheme.lightTheme.colorScheme.tertiary;
      case 'passenger onboard':
        return AppTheme.lightTheme.colorScheme.secondary;
      case 'approaching destination':
        return Colors.orange;
      case 'trip completed':
        return AppTheme.lightTheme.colorScheme.tertiary;
      default:
        return AppTheme.lightTheme.colorScheme.secondary;
    }
  }

  String _getStatusIcon() {
    switch (status.toLowerCase()) {
      case 'en route to pickup':
        return 'directions_car';
      case 'arrived at pickup':
        return 'location_on';
      case 'passenger onboard':
        return 'person';
      case 'approaching destination':
        return 'flag';
      case 'trip completed':
        return 'check_circle';
      default:
        return 'info';
    }
  }
}
