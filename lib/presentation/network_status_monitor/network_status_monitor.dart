import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/advanced_settings_section.dart';
import './widgets/battery_impact_indicator.dart';
import './widgets/connection_history_timeline.dart';
import './widgets/connection_status_header.dart';
import './widgets/data_usage_meter.dart';
import './widgets/location_broadcast_status.dart';
import './widgets/network_diagnostics_section.dart';
import './widgets/protocol_section.dart';

class NetworkStatusMonitor extends StatefulWidget {
  const NetworkStatusMonitor({Key? key}) : super(key: key);

  @override
  State<NetworkStatusMonitor> createState() => _NetworkStatusMonitorState();
}

class _NetworkStatusMonitorState extends State<NetworkStatusMonitor> {
  // Mock data for network status monitoring
  String _connectionStatus = 'optimal';
  String _signalStrength = 'Strong (4/4)';
  int _latency = 45;
  String _activeProtocol = 'MQTT';
  bool _autoFallbackEnabled = true;

  final List<Map<String, dynamic>> _connectionHistory = [
    {
      'event': 'connected',
      'timestamp': '10:13 AM',
      'reason': 'MQTT connection established successfully',
      'protocol': 'MQTT',
    },
    {
      'event': 'switched',
      'timestamp': '09:45 AM',
      'reason': 'Network timeout detected, switching to CoAP',
      'protocol': 'CoAP',
    },
    {
      'event': 'reconnected',
      'timestamp': '09:42 AM',
      'reason': 'WiFi connection restored',
      'protocol': 'MQTT',
    },
    {
      'event': 'fallback',
      'timestamp': '09:40 AM',
      'reason': 'Weak cellular signal, activating SMS backup',
      'protocol': 'SMS',
    },
    {
      'event': 'disconnected',
      'timestamp': '09:38 AM',
      'reason': 'Network connectivity lost',
      'protocol': null,
    },
  ];

  final Map<String, dynamic> _usageData = {
    'daily': {
      'total': 24.5,
      'mqtt': 18.2,
      'coap': 4.8,
      'sms': 1.5,
      'compressionSavings': 12.3,
    },
    'monthly': {
      'total': 485.7,
      'limit': 1000.0,
    },
  };

  final Map<String, dynamic> _broadcastData = {
    'lastTransmission': '2 minutes ago',
    'queueSize': 0,
    'retryAttempts': 0,
    'maxRetries': 5,
    'backoffTime': 0,
  };

  Map<String, dynamic> _diagnosticsData = {
    'pingLatency': 45,
    'bandwidth': 12.5,
    'serverConnectivity': true,
    'lastTestTime': '10:10 AM',
  };

  final Map<String, dynamic> _batteryData = {
    'currentLevel': 78.0,
    'locationServiceUsage': 15.2,
    'estimatedHours': 8.5,
    'optimizationMode': 'balanced',
    'recommendations': [
      'Reduce location accuracy to medium for better battery life',
      'Enable battery saver mode during long trips',
      'Consider increasing update interval to 45 seconds',
    ],
  };

  Map<String, dynamic> _settingsData = {
    'qosLevel': 1,
    'coapTimeout': 30.0,
    'smsCompression': true,
    'locationAccuracy': 'medium',
    'updateInterval': 30.0,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Network Status Monitor'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 6.w,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _refreshStatus,
            icon: CustomIconWidget(
              iconName: 'refresh',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 6.w,
            ),
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export_logs',
                child: Text('Export Logs'),
              ),
              const PopupMenuItem(
                value: 'clear_history',
                child: Text('Clear History'),
              ),
              const PopupMenuItem(
                value: 'troubleshoot',
                child: Text('Troubleshoot'),
              ),
            ],
            icon: CustomIconWidget(
              iconName: 'more_vert',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 6.w,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(4.w),
        child: Column(
          children: [
            // Connection Status Header
            ConnectionStatusHeader(
              connectionStatus: _connectionStatus,
              signalStrength: _signalStrength,
              latency: _latency,
            ),
            SizedBox(height: 3.h),

            // Protocol Management Section
            ProtocolSection(
              activeProtocol: _activeProtocol,
              autoFallbackEnabled: _autoFallbackEnabled,
              onProtocolChange: _onProtocolChange,
              onAutoFallbackToggle: _onAutoFallbackToggle,
            ),
            SizedBox(height: 3.h),

            // Connection History Timeline
            ConnectionHistoryTimeline(
              connectionHistory: _connectionHistory,
            ),
            SizedBox(height: 3.h),

            // Data Usage Meter
            DataUsageMeter(
              usageData: _usageData,
            ),
            SizedBox(height: 3.h),

            // Location Broadcast Status
            LocationBroadcastStatus(
              broadcastData: _broadcastData,
            ),
            SizedBox(height: 3.h),

            // Network Diagnostics Section
            NetworkDiagnosticsSection(
              diagnosticsData: _diagnosticsData,
              onRunTest: _runNetworkDiagnostics,
            ),
            SizedBox(height: 3.h),

            // Battery Impact Indicator
            BatteryImpactIndicator(
              batteryData: _batteryData,
            ),
            SizedBox(height: 3.h),

            // Advanced Settings Section
            AdvancedSettingsSection(
              settingsData: _settingsData,
              onSettingChanged: _onSettingChanged,
            ),
            SizedBox(height: 3.h),

            // Quick Actions
            _buildQuickActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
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
          Text(
            'Quick Actions',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _optimizeConnection,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'tune',
                        color: Colors.white,
                        size: 5.w,
                      ),
                      SizedBox(width: 2.w),
                      Text('Optimize'),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: OutlinedButton(
                  onPressed: _resetConnection,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'restart_alt',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 5.w,
                      ),
                      SizedBox(width: 2.w),
                      Text('Reset'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _onProtocolChange(String protocol) {
    setState(() {
      _activeProtocol = protocol;
    });

    // Simulate protocol switch
    _addConnectionHistoryEvent(
      'switched',
      'Manual protocol switch to $protocol',
      protocol,
    );
  }

  void _onAutoFallbackToggle(bool enabled) {
    setState(() {
      _autoFallbackEnabled = enabled;
    });
  }

  void _onSettingChanged(String setting, dynamic value) {
    setState(() {
      _settingsData[setting] = value;
    });
  }

  void _refreshStatus() {
    setState(() {
      _latency = 35 + (DateTime.now().millisecond % 30);
      _diagnosticsData['lastTestTime'] =
          '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')} ${DateTime.now().hour >= 12 ? 'PM' : 'AM'}';
    });
  }

  void _runNetworkDiagnostics() {
    setState(() {
      _diagnosticsData = {
        'pingLatency': 35 + (DateTime.now().millisecond % 50),
        'bandwidth': 8.5 + (DateTime.now().millisecond % 100) / 10,
        'serverConnectivity': true,
        'lastTestTime':
            '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')} ${DateTime.now().hour >= 12 ? 'PM' : 'AM'}',
      };
    });
  }

  void _addConnectionHistoryEvent(
      String event, String reason, String? protocol) {
    final now = DateTime.now();
    final timeString =
        '${now.hour}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}';

    setState(() {
      _connectionHistory.insert(0, {
        'event': event,
        'timestamp': timeString,
        'reason': reason,
        'protocol': protocol,
      });

      // Keep only last 10 events
      if (_connectionHistory.length > 10) {
        _connectionHistory.removeLast();
      }
    });
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'export_logs':
        _exportLogs();
        break;
      case 'clear_history':
        _clearHistory();
        break;
      case 'troubleshoot':
        _showTroubleshootDialog();
        break;
    }
  }

  void _exportLogs() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Network logs exported successfully'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () {},
        ),
      ),
    );
  }

  void _clearHistory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear History'),
        content: Text('Are you sure you want to clear all connection history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _connectionHistory.clear();
              });
              Navigator.pop(context);
            },
            child: Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showTroubleshootDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Network Troubleshooting'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Common solutions:'),
            SizedBox(height: 2.h),
            Text('• Check cellular/WiFi connection'),
            Text('• Restart location services'),
            Text('• Clear app cache'),
            Text('• Update app to latest version'),
            Text('• Contact support if issues persist'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to support or contact screen
            },
            child: Text('Contact Support'),
          ),
        ],
      ),
    );
  }

  void _optimizeConnection() {
    // Simulate connection optimization
    setState(() {
      _connectionStatus = 'optimal';
      _latency = 25;
      _signalStrength = 'Strong (4/4)';
    });

    _addConnectionHistoryEvent(
      'connected',
      'Connection optimized automatically',
      _activeProtocol,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Connection optimized successfully'),
      ),
    );
  }

  void _resetConnection() {
    // Simulate connection reset
    setState(() {
      _connectionStatus = 'optimal';
      _activeProtocol = 'MQTT';
      _autoFallbackEnabled = true;
    });

    _addConnectionHistoryEvent(
      'reconnected',
      'Connection reset and restored',
      'MQTT',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Connection reset successfully'),
      ),
    );
  }
}
