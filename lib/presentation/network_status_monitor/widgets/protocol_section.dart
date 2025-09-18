import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class ProtocolSection extends StatefulWidget {
  final String activeProtocol;
  final bool autoFallbackEnabled;
  final Function(String) onProtocolChange;
  final Function(bool) onAutoFallbackToggle;

  const ProtocolSection({
    Key? key,
    required this.activeProtocol,
    required this.autoFallbackEnabled,
    required this.onProtocolChange,
    required this.onAutoFallbackToggle,
  }) : super(key: key);

  @override
  State<ProtocolSection> createState() => _ProtocolSectionState();
}

class _ProtocolSectionState extends State<ProtocolSection> {
  final List<Map<String, dynamic>> protocols = [
    {
      'name': 'MQTT',
      'icon': 'cloud_queue',
      'description': 'Primary protocol for real-time updates',
      'status': 'Connected',
    },
    {
      'name': 'CoAP',
      'icon': 'router',
      'description': 'UDP fallback for low bandwidth',
      'status': 'Standby',
    },
    {
      'name': 'SMS',
      'icon': 'sms',
      'description': 'Emergency backup transmission',
      'status': 'Available',
    },
  ];

  @override
  Widget build(BuildContext context) {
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
                iconName: 'swap_horiz',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  'Protocol Management',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          ...protocols.map((protocol) => _buildProtocolItem(protocol)).toList(),
          SizedBox(height: 3.h),
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(2.w),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'auto_mode',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 5.w,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Auto Fallback',
                        style:
                            AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Automatically switch protocols when connection fails',
                        style: AppTheme.lightTheme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: widget.autoFallbackEnabled,
                  onChanged: widget.onAutoFallbackToggle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProtocolItem(Map<String, dynamic> protocol) {
    final bool isActive = protocol['name'] == widget.activeProtocol;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: isActive
            ? AppTheme.lightTheme.colorScheme.primaryContainer
            : AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: isActive
              ? AppTheme.lightTheme.colorScheme.primary
              : AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
          width: isActive ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => widget.onProtocolChange(protocol['name']),
        borderRadius: BorderRadius.circular(2.w),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: protocol['icon'],
              color: isActive
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.secondary,
              size: 6.w,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        protocol['name'],
                        style:
                            AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isActive
                              ? AppTheme.lightTheme.colorScheme.primary
                              : null,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      if (isActive)
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 2.w, vertical: 0.5.h),
                          decoration: BoxDecoration(
                            color: AppTheme.lightTheme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(1.w),
                          ),
                          child: Text(
                            'ACTIVE',
                            style: AppTheme.lightTheme.textTheme.labelSmall
                                ?.copyWith(
                              color: Colors.white,
                              fontSize: 8.sp,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    protocol['description'],
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
              decoration: BoxDecoration(
                color:
                    _getStatusColor(protocol['status']).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(1.w),
              ),
              child: Text(
                protocol['status'],
                style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                  color: _getStatusColor(protocol['status']),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'connected':
        return AppTheme.lightTheme.colorScheme.tertiary;
      case 'standby':
        return AppTheme.warningLight;
      case 'available':
        return AppTheme.lightTheme.colorScheme.secondary;
      default:
        return AppTheme.lightTheme.colorScheme.secondary;
    }
  }
}
