import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class NetworkDiagnosticsSection extends StatefulWidget {
  final Map<String, dynamic> diagnosticsData;
  final VoidCallback onRunTest;

  const NetworkDiagnosticsSection({
    Key? key,
    required this.diagnosticsData,
    required this.onRunTest,
  }) : super(key: key);

  @override
  State<NetworkDiagnosticsSection> createState() =>
      _NetworkDiagnosticsSectionState();
}

class _NetworkDiagnosticsSectionState extends State<NetworkDiagnosticsSection> {
  bool _isRunningTest = false;

  @override
  Widget build(BuildContext context) {
    final pingLatency = widget.diagnosticsData['pingLatency'] as int?;
    final bandwidth = widget.diagnosticsData['bandwidth'] as double?;
    final serverConnectivity =
        widget.diagnosticsData['serverConnectivity'] as bool;
    final lastTestTime = widget.diagnosticsData['lastTestTime'] as String?;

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
                iconName: 'network_check',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  'Network Diagnostics',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: _isRunningTest ? null : _runDiagnosticTest,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                ),
                child: _isRunningTest
                    ? SizedBox(
                        width: 4.w,
                        height: 4.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text('Run Test'),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          // Diagnostic Results
          Row(
            children: [
              Expanded(
                child: _buildDiagnosticCard(
                  'Ping Latency',
                  pingLatency != null ? '${pingLatency}ms' : 'N/A',
                  'speed',
                  _getPingColor(pingLatency),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildDiagnosticCard(
                  'Bandwidth',
                  bandwidth != null
                      ? '${bandwidth.toStringAsFixed(1)} Mbps'
                      : 'N/A',
                  'network_wifi',
                  _getBandwidthColor(bandwidth),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          // Server Connectivity
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: serverConnectivity
                  ? AppTheme.lightTheme.colorScheme.tertiary
                      .withValues(alpha: 0.1)
                  : AppTheme.errorLight.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(2.w),
              border: Border.all(
                color: serverConnectivity
                    ? AppTheme.lightTheme.colorScheme.tertiary
                        .withValues(alpha: 0.3)
                    : AppTheme.errorLight.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: serverConnectivity ? 'cloud_done' : 'cloud_off',
                  color: serverConnectivity
                      ? AppTheme.lightTheme.colorScheme.tertiary
                      : AppTheme.errorLight,
                  size: 5.w,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Server Connectivity',
                        style:
                            AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        serverConnectivity
                            ? 'Connected to tracking server'
                            : 'Server unreachable',
                        style: AppTheme.lightTheme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color: serverConnectivity
                        ? AppTheme.lightTheme.colorScheme.tertiary
                        : AppTheme.errorLight,
                    borderRadius: BorderRadius.circular(1.w),
                  ),
                  child: Text(
                    serverConnectivity ? 'ONLINE' : 'OFFLINE',
                    style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (lastTestTime != null) ...[
            SizedBox(height: 2.h),
            Text(
              'Last test: $lastTestTime',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.secondary,
              ),
            ),
          ],
          SizedBox(height: 3.h),
          // Network Quality Indicator
          _buildNetworkQualityIndicator(
              pingLatency, bandwidth, serverConnectivity),
        ],
      ),
    );
  }

  Widget _buildDiagnosticCard(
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

  Widget _buildNetworkQualityIndicator(
      int? ping, double? bandwidth, bool serverConnected) {
    String quality;
    Color qualityColor;
    String description;
    double qualityScore = 0;

    if (!serverConnected) {
      quality = 'Poor';
      qualityColor = AppTheme.errorLight;
      description = 'Server connection failed';
      qualityScore = 0.1;
    } else if (ping == null || bandwidth == null) {
      quality = 'Unknown';
      qualityColor = AppTheme.lightTheme.colorScheme.secondary;
      description = 'Run diagnostics to check quality';
      qualityScore = 0.5;
    } else {
      // Calculate quality based on ping and bandwidth
      final pingScore = ping < 50
          ? 1.0
          : ping < 100
              ? 0.7
              : ping < 200
                  ? 0.4
                  : 0.1;
      final bandwidthScore = bandwidth > 10
          ? 1.0
          : bandwidth > 5
              ? 0.7
              : bandwidth > 1
                  ? 0.4
                  : 0.1;
      qualityScore = (pingScore + bandwidthScore) / 2;

      if (qualityScore > 0.8) {
        quality = 'Excellent';
        qualityColor = AppTheme.lightTheme.colorScheme.tertiary;
        description = 'Optimal for real-time tracking';
      } else if (qualityScore > 0.6) {
        quality = 'Good';
        qualityColor = AppTheme.lightTheme.colorScheme.primary;
        description = 'Suitable for location updates';
      } else if (qualityScore > 0.3) {
        quality = 'Fair';
        qualityColor = AppTheme.warningLight;
        description = 'May experience delays';
      } else {
        quality = 'Poor';
        qualityColor = AppTheme.errorLight;
        description = 'Consider switching protocols';
      }
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: qualityColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: qualityColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'network_check',
                color: qualityColor,
                size: 5.w,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Network Quality: $quality',
                      style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: qualityColor,
                      ),
                    ),
                    Text(
                      description,
                      style: AppTheme.lightTheme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          LinearProgressIndicator(
            value: qualityScore,
            backgroundColor:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
            valueColor: AlwaysStoppedAnimation<Color>(qualityColor),
          ),
        ],
      ),
    );
  }

  Color _getPingColor(int? ping) {
    if (ping == null) return AppTheme.lightTheme.colorScheme.secondary;
    if (ping < 50) return AppTheme.lightTheme.colorScheme.tertiary;
    if (ping < 100) return AppTheme.lightTheme.colorScheme.primary;
    if (ping < 200) return AppTheme.warningLight;
    return AppTheme.errorLight;
  }

  Color _getBandwidthColor(double? bandwidth) {
    if (bandwidth == null) return AppTheme.lightTheme.colorScheme.secondary;
    if (bandwidth > 10) return AppTheme.lightTheme.colorScheme.tertiary;
    if (bandwidth > 5) return AppTheme.lightTheme.colorScheme.primary;
    if (bandwidth > 1) return AppTheme.warningLight;
    return AppTheme.errorLight;
  }

  Future<void> _runDiagnosticTest() async {
    setState(() {
      _isRunningTest = true;
    });

    // Simulate diagnostic test
    await Future.delayed(const Duration(seconds: 3));

    setState(() {
      _isRunningTest = false;
    });

    widget.onRunTest();
  }
}
