import 'package:flutter/material.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/driver_dashboard/driver_dashboard.dart';
import '../presentation/network_status_monitor/network_status_monitor.dart';
import '../presentation/driver_profile_settings/driver_profile_settings.dart';
import '../presentation/live_trip_tracking/live_trip_tracking.dart';
import '../presentation/passenger_home/passenger_home.dart';
import '../presentation/login/login_screen.dart';

class AppRoutes {
  static const String initial = '/login';
  static const String splashScreen = '/splash-screen';
  static const String login = '/login';
  static const String driverDashboard = '/driver-dashboard';
  static const String passengerHome = '/passenger-home';
  static const String driverProfileSettings = '/driver-profile-settings';
  static const String liveTripTracking = '/live-trip-tracking';
  static const String networkStatusMonitor = '/network-status-monitor';

  static Map<String, WidgetBuilder> get routes => {
        splashScreen: (context) => const SplashScreen(),
        login: (context) => const LoginScreen(),
        driverDashboard: (context) => const DriverDashboard(),
        passengerHome: (context) => const PassengerHome(),
        driverProfileSettings: (context) => const DriverProfileSettings(),
        liveTripTracking: (context) => const LiveTripTracking(),
        networkStatusMonitor: (context) => const NetworkStatusMonitor(),
      };
}
