import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/animated_logo_widget.dart';
import './widgets/gradient_background_widget.dart';
import './widgets/initialization_status_widget.dart';
import './widgets/permission_request_widget.dart';
import './widgets/retry_connection_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String _currentStatus = 'Initializing FleetTracker...';
  bool _showRetryOption = false;
  bool _showPermissionRequest = false;
  bool _isInitializing = true;
  String _errorMessage = '';
  Timer? _timeoutTimer;
  Timer? _statusTimer;

  // Mock initialization states
  final List<Map<String, dynamic>> _initializationSteps = [
    {'status': 'Initializing FleetTracker...', 'duration': 800},
    {'status': 'Checking GPS services...', 'duration': 600},
    {'status': 'Testing MQTT connection...', 'duration': 700},
    {'status': 'Verifying CoAP fallback...', 'duration': 500},
    {'status': 'Loading cached data...', 'duration': 400},
    {'status': 'Preparing location services...', 'duration': 600},
  ];

  int _currentStepIndex = 0;

  @override
  void initState() {
    super.initState();
    _setSystemUIOverlay();
    _startInitialization();
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    _statusTimer?.cancel();
    super.dispose();
  }

  void _setSystemUIOverlay() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppTheme.lightTheme.primaryColor,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  void _startInitialization() {
    _timeoutTimer = Timer(const Duration(seconds: 8), () {
      if (mounted && _isInitializing) {
        _handleInitializationTimeout();
      }
    });

    _runInitializationSteps();
  }

  void _runInitializationSteps() {
    if (_currentStepIndex < _initializationSteps.length) {
      final step = _initializationSteps[_currentStepIndex];

      setState(() {
        _currentStatus = step['status'] as String;
      });

      _statusTimer = Timer(Duration(milliseconds: step['duration'] as int), () {
        if (mounted) {
          _currentStepIndex++;
          if (_currentStepIndex < _initializationSteps.length) {
            _runInitializationSteps();
          } else {
            _completeInitialization();
          }
        }
      });
    }
  }

  void _completeInitialization() {
    _timeoutTimer?.cancel();
    _statusTimer?.cancel();

    setState(() {
      _isInitializing = false;
      _currentStatus = 'Ready to track!';
    });

    // Simulate authentication check and navigation
    Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        _navigateToNextScreen();
      }
    });
  }

  void _handleInitializationTimeout() {
    setState(() {
      _isInitializing = false;
      _showRetryOption = true;
      _errorMessage =
          'Network timeout. Please check your connection and try again.';
    });
  }

  void _handlePermissionDenied() {
    setState(() {
      _isInitializing = false;
      _showPermissionRequest = true;
    });
  }

  void _retryInitialization() {
    setState(() {
      _showRetryOption = false;
      _showPermissionRequest = false;
      _isInitializing = true;
      _currentStepIndex = 0;
      _currentStatus = 'Retrying initialization...';
    });

    _startInitialization();
  }

  void _requestLocationPermission() {
    // Simulate permission request
    Timer(const Duration(milliseconds: 1000), () {
      if (mounted) {
        // Simulate permission granted
        _retryInitialization();
      }
    });
  }

  void _navigateToNextScreen() {
    // Mock user authentication status
    final bool isDriverAuthenticated = DateTime.now().millisecond % 3 == 0;
    final bool isPassenger = DateTime.now().millisecond % 2 == 0;

    String nextRoute;
    if (isDriverAuthenticated) {
      nextRoute = '/driver-dashboard';
    } else if (isPassenger) {
      nextRoute = '/passenger-home';
    } else {
      nextRoute = '/driver-dashboard'; // Default fallback
    }

    Navigator.pushReplacementNamed(context, nextRoute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GradientBackgroundWidget(
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo section
                    const AnimatedLogoWidget(),

                    SizedBox(height: 8.h),

                    // Status section
                    if (_isInitializing) ...[
                      InitializationStatusWidget(
                        statusText: _currentStatus,
                        isLoading: true,
                      ),
                    ] else if (_showRetryOption) ...[
                      RetryConnectionWidget(
                        onRetry: _retryInitialization,
                        errorMessage: _errorMessage,
                      ),
                    ] else if (_showPermissionRequest) ...[
                      PermissionRequestWidget(
                        onGrantPermission: _requestLocationPermission,
                        permissionType: 'location',
                      ),
                    ] else ...[
                      InitializationStatusWidget(
                        statusText: _currentStatus,
                        isLoading: false,
                        statusColor: AppTheme.successLight,
                      ),
                    ],
                  ],
                ),
              ),

              // Footer section
              Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Column(
                  children: [
                    Text(
                      'Real-time GPS Tracking',
                      style: GoogleFonts.inter(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'v1.0.0 • Optimized for Low-Bandwidth',
                      style: GoogleFonts.inter(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w300,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}