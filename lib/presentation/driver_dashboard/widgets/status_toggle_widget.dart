import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class StatusToggleWidget extends StatefulWidget {
  final String currentStatus;
  final Function(String) onStatusChanged;

  const StatusToggleWidget({
    Key? key,
    required this.currentStatus,
    required this.onStatusChanged,
  }) : super(key: key);

  @override
  State<StatusToggleWidget> createState() => _StatusToggleWidgetState();
}

class _StatusToggleWidgetState extends State<StatusToggleWidget> {
  bool _showAdvancedOptions = false;
  String _customMessage = '';

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return AppTheme.lightTheme.colorScheme.tertiary;
      case 'busy':
        return AppTheme.warningLight;
      case 'offline':
        return AppTheme.lightTheme.colorScheme.outline;
      default:
        return AppTheme.lightTheme.colorScheme.secondary;
    }
  }

  void _handleStatusTap(String status) {
    HapticFeedback.mediumImpact();
    widget.onStatusChanged(status);
  }

  void _handleLongPress() {
    HapticFeedback.heavyImpact();
    setState(() {
      _showAdvancedOptions = !_showAdvancedOptions;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: _getStatusColor(widget.currentStatus).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _getStatusColor(widget.currentStatus).withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          GestureDetector(
            onLongPress: _handleLongPress,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
              child: Column(
                children: [
                  Text(
                    'Driver Status',
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatusButton('Available'),
                      _buildStatusButton('Busy'),
                      _buildStatusButton('Offline'),
                    ],
                  ),
                  if (widget.currentStatus.toLowerCase() != 'offline') ...[
                    SizedBox(height: 2.h),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'radio_button_checked',
                            color: _getStatusColor(widget.currentStatus),
                            size: 16,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Broadcasting location every 15 seconds',
                            style: AppTheme.lightTheme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_showAdvancedOptions) _buildAdvancedOptions(),
        ],
      ),
    );
  }

  Widget _buildStatusButton(String status) {
    final bool isSelected =
        widget.currentStatus.toLowerCase() == status.toLowerCase();
    final Color statusColor = _getStatusColor(status);

    return Expanded(
      child: GestureDetector(
        onTap: () => _handleStatusTap(status),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 1.w),
          padding: EdgeInsets.symmetric(vertical: 2.h),
          decoration: BoxDecoration(
            color: isSelected ? statusColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: statusColor,
              width: isSelected ? 0 : 1,
            ),
          ),
          child: Column(
            children: [
              CustomIconWidget(
                iconName: _getStatusIcon(status),
                color: isSelected ? Colors.white : statusColor,
                size: 24,
              ),
              SizedBox(height: 0.5.h),
              Text(
                status,
                style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                  color: isSelected ? Colors.white : statusColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return 'check_circle';
      case 'busy':
        return 'schedule';
      case 'offline':
        return 'power_settings_new';
      default:
        return 'help_outline';
    }
  }

  Widget _buildAdvancedOptions() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Advanced Options',
            style: AppTheme.lightTheme.textTheme.titleSmall,
          ),
          SizedBox(height: 2.h),
          TextField(
            onChanged: (value) => _customMessage = value,
            decoration: InputDecoration(
              hintText: 'Custom status message...',
              prefixIcon: CustomIconWidget(
                iconName: 'message',
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
            ),
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Start break timer
                    setState(() => _showAdvancedOptions = false);
                  },
                  icon: CustomIconWidget(
                    iconName: 'coffee',
                    color: Colors.white,
                    size: 18,
                  ),
                  label: Text('Break Timer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // End shift
                    widget.onStatusChanged('Offline');
                    setState(() => _showAdvancedOptions = false);
                  },
                  icon: CustomIconWidget(
                    iconName: 'logout',
                    color: Colors.white,
                    size: 18,
                  ),
                  label: Text('End Shift'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.errorLight,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
