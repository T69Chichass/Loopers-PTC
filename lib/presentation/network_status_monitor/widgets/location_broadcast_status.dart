import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class LocationBroadcastStatus extends StatelessWidget {
  final Map<String, dynamic> broadcastData;

  const LocationBroadcastStatus({
    Key? key,
    required this.broadcastData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final lastTransmission = broadcastData['lastTransmission'] as String;
    final queueSize = broadcastData['queueSize'] as int;
    final retryAttempts = broadcastData['retryAttempts'] as int;
    final maxRetries = broadcastData['maxRetries'] as int;
    final backoffTime = broadcastData['backoffTime'] as int;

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
                iconName: 'broadcast_on_personal',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  'Location Broadcast Status',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                width: 3.w,
                height: 3.w,
                decoration: BoxDecoration(
                  color: queueSize > 0
                      ? AppTheme.warningLight
                      : AppTheme.lightTheme.colorScheme.tertiary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          // Last Transmission
          _buildStatusItem(
            'Last Successful Transmission',
            lastTransmission,
            'check_circle',
            AppTheme.lightTheme.colorScheme.tertiary,
          ),
          SizedBox(height: 2.h),
          // Queue Status
          _buildStatusItem(
            'Pending Updates',
            queueSize > 0 ? '$queueSize locations queued' : 'All updates sent',
            'queue',
            queueSize > 0
                ? AppTheme.warningLight
                : AppTheme.lightTheme.colorScheme.tertiary,
          ),
          SizedBox(height: 2.h),
          // Retry Status
          if (retryAttempts > 0) ...[
            _buildRetryStatus(retryAttempts, maxRetries, backoffTime),
            SizedBox(height: 2.h),
          ],
          // Exponential Backoff Visualization
          if (retryAttempts > 0)
            _buildBackoffVisualization(retryAttempts, maxRetries, backoffTime),
        ],
      ),
    );
  }

  Widget _buildStatusItem(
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
      child: Row(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: color,
            size: 5.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.secondary,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  value,
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetryStatus(int attempts, int maxRetries, int backoffTime) {
    final double progress = attempts / maxRetries;
    final Color progressColor = progress > 0.8
        ? AppTheme.errorLight
        : progress > 0.5
            ? AppTheme.warningLight
            : AppTheme.lightTheme.colorScheme.primary;

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: progressColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: progressColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'refresh',
                color: progressColor,
                size: 5.w,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  'Retry Attempts',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$attempts / $maxRetries',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: progressColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          LinearProgressIndicator(
            value: progress,
            backgroundColor:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
            valueColor: AlwaysStoppedAnimation<Color>(progressColor),
          ),
          SizedBox(height: 1.h),
          Text(
            'Next retry in ${backoffTime}s',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackoffVisualization(
      int attempts, int maxRetries, int currentBackoff) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primaryContainer
            .withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(2.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Exponential Backoff Pattern',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(maxRetries, (index) {
              final backoffTime =
                  (index + 1) * (index + 1) * 2; // 2s, 8s, 18s, 32s, 50s
              final isActive = index < attempts;
              final isCurrent = index == attempts - 1;

              return Column(
                children: [
                  Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? AppTheme.warningLight
                          : isActive
                              ? AppTheme.errorLight
                              : AppTheme.lightTheme.colorScheme.outline
                                  .withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isCurrent
                            ? AppTheme.warningLight
                            : isActive
                                ? AppTheme.errorLight
                                : AppTheme.lightTheme.colorScheme.outline,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style:
                            AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                          color: isActive
                              ? Colors.white
                              : AppTheme.lightTheme.colorScheme.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    '${backoffTime}s',
                    style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                      color: isCurrent
                          ? AppTheme.warningLight
                          : isActive
                              ? AppTheme.errorLight
                              : AppTheme.lightTheme.colorScheme.secondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
