import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class AdvancedSettingsSection extends StatefulWidget {
  final Map<String, dynamic> settingsData;
  final Function(String, dynamic) onSettingChanged;

  const AdvancedSettingsSection({
    Key? key,
    required this.settingsData,
    required this.onSettingChanged,
  }) : super(key: key);

  @override
  State<AdvancedSettingsSection> createState() =>
      _AdvancedSettingsSectionState();
}

class _AdvancedSettingsSectionState extends State<AdvancedSettingsSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final qosLevel = widget.settingsData['qosLevel'] as int;
    final coapTimeout = (widget.settingsData['coapTimeout'] as num).toDouble();
    final smsCompression = widget.settingsData['smsCompression'] as bool;
    final locationAccuracy = widget.settingsData['locationAccuracy'] as String;
    final updateInterval =
        (widget.settingsData['updateInterval'] as num).toDouble();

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
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(2.w),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'settings',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 6.w,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Text(
                    'Advanced Settings',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                CustomIconWidget(
                  iconName: _isExpanded ? 'expand_less' : 'expand_more',
                  color: AppTheme.lightTheme.colorScheme.secondary,
                  size: 6.w,
                ),
              ],
            ),
          ),
          if (_isExpanded) ...[
            SizedBox(height: 3.h),
            // MQTT QoS Level
            _buildQoSSelector(qosLevel),
            SizedBox(height: 3.h),
            // CoAP Timeout
            _buildTimeoutSlider(coapTimeout),
            SizedBox(height: 3.h),
            // SMS Compression
            _buildCompressionToggle(smsCompression),
            SizedBox(height: 3.h),
            // Location Accuracy
            _buildAccuracySelector(locationAccuracy),
            SizedBox(height: 3.h),
            // Update Interval
            _buildUpdateIntervalSlider(updateInterval),
            SizedBox(height: 3.h),
            // Reset to Defaults
            _buildResetButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildQoSSelector(int currentQoS) {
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
          Row(
            children: [
              CustomIconWidget(
                iconName: 'priority_high',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 5.w,
              ),
              SizedBox(width: 2.w),
              Text(
                'MQTT Quality of Service (QoS)',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _buildQoSOption(
                    0, 'At most once', 'Fire and forget', currentQoS == 0),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildQoSOption(1, 'At least once',
                    'Acknowledged delivery', currentQoS == 1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQoSOption(
      int level, String title, String description, bool isSelected) {
    return InkWell(
      onTap: () => widget.onSettingChanged('qosLevel', level),
      borderRadius: BorderRadius.circular(2.w),
      child: Container(
        padding: EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(2.w),
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              'QoS $level',
              style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color:
                    isSelected ? AppTheme.lightTheme.colorScheme.primary : null,
              ),
            ),
            SizedBox(height: 0.5.h),
            Text(
              title,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              description,
              style: AppTheme.lightTheme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeoutSlider(double currentTimeout) {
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
          Row(
            children: [
              CustomIconWidget(
                iconName: 'timer',
                color: AppTheme.warningLight,
                size: 5.w,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  'CoAP Timeout',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${currentTimeout.toInt()}s',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.warningLight,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Slider(
            value: currentTimeout,
            min: 5,
            max: 60,
            divisions: 11,
            onChanged: (value) => widget.onSettingChanged('coapTimeout', value),
          ),
          Text(
            'Timeout duration for CoAP UDP requests',
            style: AppTheme.lightTheme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildCompressionToggle(bool isEnabled) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: isEnabled
            ? AppTheme.lightTheme.colorScheme.tertiary.withValues(alpha: 0.1)
            : AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: isEnabled
              ? AppTheme.lightTheme.colorScheme.tertiary.withValues(alpha: 0.3)
              : AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: 'compress',
            color: isEnabled
                ? AppTheme.lightTheme.colorScheme.tertiary
                : AppTheme.lightTheme.colorScheme.secondary,
            size: 5.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SMS Compression',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Compress location data for SMS transmission',
                  style: AppTheme.lightTheme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Switch(
            value: isEnabled,
            onChanged: (value) =>
                widget.onSettingChanged('smsCompression', value),
          ),
        ],
      ),
    );
  }

  Widget _buildAccuracySelector(String currentAccuracy) {
    final List<Map<String, dynamic>> accuracyOptions = [
      {
        'value': 'high',
        'label': 'High',
        'description': '1-3m accuracy',
        'icon': 'gps_fixed'
      },
      {
        'value': 'medium',
        'label': 'Medium',
        'description': '3-10m accuracy',
        'icon': 'location_on'
      },
      {
        'value': 'low',
        'label': 'Low',
        'description': '10-100m accuracy',
        'icon': 'location_searching'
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
          Row(
            children: [
              CustomIconWidget(
                iconName: 'my_location',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 5.w,
              ),
              SizedBox(width: 2.w),
              Text(
                'Location Accuracy',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: accuracyOptions.map((option) {
              final isSelected = option['value'] == currentAccuracy;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(
                      right: option == accuracyOptions.last ? 0 : 2.w),
                  child: InkWell(
                    onTap: () => widget.onSettingChanged(
                        'locationAccuracy', option['value']),
                    borderRadius: BorderRadius.circular(2.w),
                    child: Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.lightTheme.colorScheme.primary
                                .withValues(alpha: 0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(2.w),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.lightTheme.colorScheme.primary
                              : AppTheme.lightTheme.colorScheme.outline
                                  .withValues(alpha: 0.3),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          CustomIconWidget(
                            iconName: option['icon'],
                            color: isSelected
                                ? AppTheme.lightTheme.colorScheme.primary
                                : AppTheme.lightTheme.colorScheme.secondary,
                            size: 5.w,
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            option['label'],
                            style: AppTheme.lightTheme.textTheme.bodyMedium
                                ?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppTheme.lightTheme.colorScheme.primary
                                  : null,
                            ),
                          ),
                          Text(
                            option['description'],
                            style: AppTheme.lightTheme.textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateIntervalSlider(double currentInterval) {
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
          Row(
            children: [
              CustomIconWidget(
                iconName: 'update',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 5.w,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  'Update Interval',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${currentInterval.toInt()}s',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Slider(
            value: currentInterval,
            min: 15,
            max: 120,
            divisions: 7,
            onChanged: (value) =>
                widget.onSettingChanged('updateInterval', value),
          ),
          Text(
            'Frequency of location updates (lower = more battery usage)',
            style: AppTheme.lightTheme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildResetButton() {
    return Container(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () {
          _showResetDialog();
        },
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: AppTheme.errorLight),
          foregroundColor: AppTheme.errorLight,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'restore',
              color: AppTheme.errorLight,
              size: 5.w,
            ),
            SizedBox(width: 2.w),
            Text('Reset to Defaults'),
          ],
        ),
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Reset Settings'),
          content: Text(
              'Are you sure you want to reset all advanced settings to their default values?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                // Reset all settings to defaults
                widget.onSettingChanged('qosLevel', 1);
                widget.onSettingChanged('coapTimeout', 30.0);
                widget.onSettingChanged('smsCompression', true);
                widget.onSettingChanged('locationAccuracy', 'medium');
                widget.onSettingChanged('updateInterval', 30.0);
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorLight,
              ),
              child: Text('Reset'),
            ),
          ],
        );
      },
    );
  }
}
