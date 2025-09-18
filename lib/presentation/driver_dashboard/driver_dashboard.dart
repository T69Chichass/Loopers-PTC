import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/auth_service.dart';
import '../../services/fleet_service.dart';
import './widgets/bottom_navigation_widget.dart';
import './widgets/current_location_widget.dart';
import './widgets/location_settings_widget.dart';
import './widgets/network_status_widget.dart';
import './widgets/stats_cards_widget.dart';
import './widgets/status_toggle_widget.dart';
import './widgets/trip_controls_widget.dart';

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({Key? key}) : super(key: key);

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard>
    with TickerProviderStateMixin {
  // Driver Status
  String _currentStatus = 'Available';
  bool _isTripActive = false;
  int _currentNavIndex = 0;

  // Location Data
  String _currentAddress =
      '123 Main Street, Downtown District, Metro City, State 12345';
  String _gpsAccuracy = 'High';
  DateTime _lastBroadcast = DateTime.now().subtract(Duration(seconds: 12));

  // Network Status
  String _activeProtocol = 'MQTT';
  String _signalStrength = 'Excellent';
  bool _batteryOptimized = true;

  // Stats
  int _todayTrips = 0;
  double _todayEarnings = 0.0;
  String _onlineDuration = '0.0';

  // Settings
  int _broadcastInterval = 15;
  double _dataUsage = 34.2;

  // Animation Controllers
  late AnimationController _refreshController;
  late Animation<double> _refreshAnimation;

  // Driver Profile
  Map<String, dynamic>? _driverProfile;
  String? _currentDriverId;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadDriverProfile();
    _startLocationUpdates();
  }

  void _initializeAnimations() {
    _refreshController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    _refreshAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _refreshController,
      curve: Curves.easeInOut,
    ));
  }

  Future<void> _loadDriverProfile() async {
    try {
      final user = AuthService.instance.currentUser;
      if (user != null) {
        final profile = await FleetService.instance.getDriverProfile(user.id);
        if (profile != null) {
          setState(() {
            _driverProfile = profile;
            _currentDriverId = profile['id'];
            _currentStatus = profile['driver_status'] ?? 'offline';
          });
          await _loadTodayStats();
        }
      }
    } catch (error) {
      debugPrint('Error loading driver profile: $error');
    }
  }

  Future<void> _loadTodayStats() async {
    try {
      if (_currentDriverId != null) {
        final stats =
            await FleetService.instance.getTodayStats(_currentDriverId!);
        setState(() {
          _todayTrips = stats['today_trips'] ?? 0;
          _todayEarnings = stats['today_earnings']?.toDouble() ?? 0.0;
          _onlineDuration = stats['online_duration'] ?? '0.0';
        });
      }
    } catch (error) {
      debugPrint('Error loading today stats: $error');
    }
  }

  void _startLocationUpdates() {
    // Simulate location updates and sync with Supabase
    Future.delayed(Duration(seconds: _broadcastInterval), () {
      if (mounted && _currentStatus != 'offline') {
        setState(() {
          _lastBroadcast = DateTime.now();
        });

        // Update location in Supabase
        if (_currentDriverId != null) {
          _updateLocationInDatabase();
        }

        _startLocationUpdates();
      }
    });
  }

  Future<void> _updateLocationInDatabase() async {
    try {
      // Mock GPS coordinates - in real app, get from GPS
      await FleetService.instance.updateDriverLocation(
        _currentDriverId!,
        40.7128, // Mock latitude
        -74.0060, // Mock longitude
        5.0, // Mock accuracy
      );
    } catch (error) {
      debugPrint('Error updating location: $error');
    }
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  void _handleStatusChange(String newStatus) async {
    try {
      if (_currentDriverId != null) {
        await FleetService.instance
            .updateDriverStatus(_currentDriverId!, newStatus);

        setState(() {
          _currentStatus = newStatus;
          if (newStatus == 'offline') {
            _isTripActive = false;
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status changed to $newStatus'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: $error'),
          backgroundColor: AppTheme.errorLight,
        ),
      );
    }
  }

  void _handleStartTrip() {
    if (_currentStatus == 'offline') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please go online to start a trip'),
          backgroundColor: AppTheme.warningLight,
        ),
      );
      return;
    }

    setState(() {
      _isTripActive = true;
      _currentStatus = 'busy';
    });

    // Update status in database
    if (_currentDriverId != null) {
      FleetService.instance.updateDriverStatus(_currentDriverId!, 'busy');
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Trip started - Broadcasting location'),
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
      ),
    );
  }

  void _handleEndTrip() async {
    setState(() {
      _isTripActive = false;
      _currentStatus = 'available';
    });

    // Update status in database
    if (_currentDriverId != null) {
      try {
        await FleetService.instance
            .updateDriverStatus(_currentDriverId!, 'available');

        // Reload stats to get updated data
        await _loadTodayStats();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Trip completed - Stats updated'),
            backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
          ),
        );
      } catch (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error completing trip: $error'),
            backgroundColor: AppTheme.errorLight,
          ),
        );
      }
    }
  }

  void _handleEmergencyPanic() async {
    HapticFeedback.heavyImpact();

    // Send emergency alert to database
    if (_currentDriverId != null) {
      try {
        await FleetService.instance.sendEmergencyAlert(
          _currentDriverId!,
          null, // No specific trip ID
          40.7128, // Mock coordinates - in real app, get current location
          -74.0060,
          'Driver emergency panic button activated',
        );

        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'warning',
                    color: AppTheme.errorLight,
                    size: 24,
                  ),
                  SizedBox(width: 2.w),
                  Text('Emergency Alert Sent'),
                ],
              ),
              content: Text(
                'Emergency signal sent to dispatch and emergency contacts. Help is on the way.',
                style: AppTheme.lightTheme.textTheme.bodyMedium,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      } catch (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send emergency alert: $error'),
            backgroundColor: AppTheme.errorLight,
          ),
        );
      }
    }
  }

  void _handleNetworkStatusTap() {
    Navigator.pushNamed(context, '/network-status-monitor');
  }

  void _handleIntervalChange(int newInterval) {
    setState(() {
      _broadcastInterval = newInterval;
    });
  }

  Future<void> _handleRefresh() async {
    _refreshController.forward();

    try {
      await _loadDriverProfile();
      await _loadTodayStats();

      setState(() {
        _lastBroadcast = DateTime.now();
        _signalStrength =
            ['Excellent', 'Good', 'Fair'][DateTime.now().millisecond % 3];
        _dataUsage = (DateTime.now().millisecond % 100).toDouble();
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Refresh failed: $error'),
          backgroundColor: AppTheme.errorLight,
        ),
      );
    }

    _refreshController.reverse();
  }

  void _handleNavigation(int index) {
    setState(() {
      _currentNavIndex = index;
    });

    switch (index) {
      case 0:
        // Already on dashboard
        break;
      case 1:
        // Navigate to trips
        Navigator.pushNamed(context, '/live-trip-tracking');
        break;
      case 2:
        // Navigate to earnings (not implemented in this demo)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Earnings screen - Coming soon')),
        );
        break;
      case 3:
        Navigator.pushNamed(context, '/driver-profile-settings');
        break;
    }
  }

  void _handleTripHistoryTap() {
    Navigator.pushNamed(context, '/live-trip-tracking');
  }

  void _handleLogout() async {
    try {
      await AuthService.instance.signOut();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $error'),
          backgroundColor: AppTheme.errorLight,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('FleetTracker Driver'),
        actions: [
          IconButton(
            onPressed: _handleNetworkStatusTap,
            icon: CustomIconWidget(
              iconName: 'signal_cellular_alt',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 24,
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'profile') {
                Navigator.pushNamed(context, '/driver-profile-settings');
              } else if (value == 'logout') {
                _handleLogout();
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'person',
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      size: 20,
                    ),
                    SizedBox(width: 2.w),
                    Text('Profile'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'logout',
                      color: AppTheme.errorLight,
                      size: 20,
                    ),
                    SizedBox(width: 2.w),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
            child: Padding(
              padding: EdgeInsets.all(2.w),
              child: CustomIconWidget(
                iconName: 'person',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 24,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Toggle
              StatusToggleWidget(
                currentStatus: _currentStatus,
                onStatusChanged: _handleStatusChange,
              ),

              // Network Status
              NetworkStatusWidget(
                activeProtocol: _activeProtocol,
                signalStrength: _signalStrength,
                batteryOptimized: _batteryOptimized,
                onTap: _handleNetworkStatusTap,
              ),

              SizedBox(height: 1.h),

              // Current Location
              CurrentLocationWidget(
                currentAddress: _currentAddress,
                gpsAccuracy: _gpsAccuracy,
                lastBroadcast: _lastBroadcast,
              ),

              // Trip Controls
              TripControlsWidget(
                isTripActive: _isTripActive,
                onStartTrip: _handleStartTrip,
                onEndTrip: _handleEndTrip,
                onEmergencyPanic: _handleEmergencyPanic,
              ),

              // Stats Cards
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                child: Text(
                  'Today\'s Performance',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              StatsCardsWidget(
                todayTrips: _todayTrips,
                todayEarnings: _todayEarnings,
                onlineDuration: _onlineDuration,
              ),

              // Location Settings
              LocationSettingsWidget(
                broadcastInterval: _broadcastInterval,
                dataUsage: _dataUsage,
                onIntervalChanged: _handleIntervalChange,
              ),

              SizedBox(height: 10.h), // Bottom navigation space
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _handleTripHistoryTap,
        child: CustomIconWidget(
          iconName: 'history',
          color: Colors.white,
          size: 24,
        ),
        tooltip: 'Trip History',
      ),
      bottomNavigationBar: BottomNavigationWidget(
        currentIndex: _currentNavIndex,
        onTap: _handleNavigation,
      ),
    );
  }
}
