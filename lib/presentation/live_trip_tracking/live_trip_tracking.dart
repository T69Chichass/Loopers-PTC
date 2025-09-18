import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/chat_bottom_sheet.dart';
import './widgets/driver_info_card.dart';
import './widgets/emergency_button.dart';
import './widgets/trip_details_bottom_sheet.dart';
import './widgets/trip_status_indicator.dart';

class LiveTripTracking extends StatefulWidget {
  const LiveTripTracking({Key? key}) : super(key: key);

  @override
  State<LiveTripTracking> createState() => _LiveTripTrackingState();
}

class _LiveTripTrackingState extends State<LiveTripTracking> {
  GoogleMapController? _mapController;
  Timer? _locationTimer;

  // Map and location variables
  LatLng _currentDriverLocation = const LatLng(40.7128, -74.0060); // New York
  LatLng _pickupLocation = const LatLng(40.7589, -73.9851); // Times Square
  LatLng _destinationLocation =
      const LatLng(40.6892, -74.0445); // Statue of Liberty
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  // Trip state variables
  String _currentStatus = 'En Route to Pickup';
  String _estimatedTime = '8 mins';
  bool _isBottomSheetVisible = false;
  bool _isChatVisible = false;

  // Mock data
  final Map<String, dynamic> _driverData = {
    "id": "driver_001",
    "name": "Michael Rodriguez",
    "photo":
        "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face",
    "rating": 4.8,
    "vehicle": "Toyota Camry",
    "licensePlate": "NYC-4567",
    "phone": "+1-555-0123",
  };

  final Map<String, dynamic> _tripData = {
    "tripId": "TRIP_20250916_001",
    "bookingTime": "09:45 AM",
    "tripType": "Standard",
    "pickup": "Times Square, Manhattan, NY",
    "destination": "Statue of Liberty, NY",
    "distance": 12.5,
    "estimatedDuration": "25 mins",
    "baseFare": 8.50,
    "distanceCharge": 15.75,
    "timeCharge": 4.25,
    "serviceFee": 2.50,
    "totalFare": 31.00,
    "paymentMethod": "Credit Card",
  };

  final List<Map<String, dynamic>> _chatMessages = [
    {
      "text":
          "Hi! I'm on my way to pick you up. I'll be there in about 8 minutes.",
      "timestamp": "10:02 AM",
      "isFromDriver": true,
    },
    {
      "text": "Great! I'll be waiting at the main entrance.",
      "timestamp": "10:03 AM",
      "isFromDriver": false,
    },
    {
      "text":
          "Perfect! Look for a white Toyota Camry with license plate NYC-4567.",
      "timestamp": "10:04 AM",
      "isFromDriver": true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeMap();
    _startLocationUpdates();
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    await _requestLocationPermission();
    _updateMarkers();
    _updatePolyline();
  }

  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Location permission is required for trip tracking',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
            ),
          ),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
        ),
      );
    }
  }

  void _startLocationUpdates() {
    _locationTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      _simulateDriverMovement();
      _updateTripStatus();
    });
  }

  void _simulateDriverMovement() {
    // Simulate driver movement towards pickup/destination
    setState(() {
      // Move driver slightly towards current target
      double latDiff =
          (_pickupLocation.latitude - _currentDriverLocation.latitude) * 0.1;
      double lngDiff =
          (_pickupLocation.longitude - _currentDriverLocation.longitude) * 0.1;

      _currentDriverLocation = LatLng(
        _currentDriverLocation.latitude + latDiff,
        _currentDriverLocation.longitude + lngDiff,
      );

      _updateMarkers();
      _updateETA();
    });
  }

  void _updateTripStatus() {
    // Simulate trip status progression
    final statuses = [
      'En Route to Pickup',
      'Arrived at Pickup',
      'Passenger Onboard',
      'Approaching Destination',
      'Trip Completed'
    ];

    final currentIndex = statuses.indexOf(_currentStatus);
    if (currentIndex < statuses.length - 1) {
      setState(() {
        _currentStatus = statuses[currentIndex + 1];
      });
    }
  }

  void _updateETA() {
    // Calculate distance and update ETA
    double distance = Geolocator.distanceBetween(
      _currentDriverLocation.latitude,
      _currentDriverLocation.longitude,
      _pickupLocation.latitude,
      _pickupLocation.longitude,
    );

    int estimatedMinutes = (distance / 1000 * 2).round(); // Rough calculation
    setState(() {
      _estimatedTime =
          estimatedMinutes > 0 ? '$estimatedMinutes mins' : 'Arriving now';
    });
  }

  void _updateMarkers() {
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('driver'),
          position: _currentDriverLocation,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: InfoWindow(
            title: _driverData["name"] as String,
            snippet: 'Your driver',
          ),
        ),
        Marker(
          markerId: const MarkerId('pickup'),
          position: _pickupLocation,
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: const InfoWindow(
            title: 'Pickup Location',
            snippet: 'Times Square',
          ),
        ),
        Marker(
          markerId: const MarkerId('destination'),
          position: _destinationLocation,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(
            title: 'Destination',
            snippet: 'Statue of Liberty',
          ),
        ),
      };
    });
  }

  void _updatePolyline() {
    setState(() {
      _polylines = {
        Polyline(
          polylineId: const PolylineId('route'),
          points: [_pickupLocation, _destinationLocation],
          color: AppTheme.lightTheme.colorScheme.primary,
          width: 4,
          patterns: [PatternItem.dash(20), PatternItem.gap(10)],
        ),
      };
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _fitMapToMarkers();
  }

  void _fitMapToMarkers() {
    if (_mapController != null) {
      LatLngBounds bounds = LatLngBounds(
        southwest: LatLng(
          [
            _currentDriverLocation.latitude,
            _pickupLocation.latitude,
            _destinationLocation.latitude
          ].reduce((a, b) => a < b ? a : b),
          [
            _currentDriverLocation.longitude,
            _pickupLocation.longitude,
            _destinationLocation.longitude
          ].reduce((a, b) => a < b ? a : b),
        ),
        northeast: LatLng(
          [
            _currentDriverLocation.latitude,
            _pickupLocation.latitude,
            _destinationLocation.latitude
          ].reduce((a, b) => a > b ? a : b),
          [
            _currentDriverLocation.longitude,
            _pickupLocation.longitude,
            _destinationLocation.longitude
          ].reduce((a, b) => a > b ? a : b),
        ),
      );

      _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100.0),
      );
    }
  }

  void _handleCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Calling ${_driverData["name"]}...',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
      ),
    );
  }

  void _handleMessage() {
    setState(() {
      _isChatVisible = true;
    });
  }

  void _handleEmergency() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Emergency alert sent to contacts and support team',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _sendMessage(String message) {
    setState(() {
      _chatMessages.add({
        "text": message,
        "timestamp":
            "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}",
        "isFromDriver": false,
      });
    });
  }

  void _showTripDetails() {
    setState(() {
      _isBottomSheetVisible = true;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TripDetailsBottomSheet(
        tripData: _tripData,
        onClose: () {
          Navigator.pop(context);
          setState(() {
            _isBottomSheetVisible = false;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _currentDriverLocation,
              zoom: 12.0,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),

          // Top Status Bar
          Positioned(
            top: MediaQuery.of(context).padding.top + 2.h,
            left: 4.w,
            right: 4.w,
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: CustomIconWidget(
                      iconName: 'arrow_back',
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      size: 24,
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: TripStatusIndicator(
                    status: _currentStatus,
                    estimatedTime: _estimatedTime,
                  ),
                ),
              ],
            ),
          ),

          // Emergency Button
          EmergencyButton(
            onPressed: _handleEmergency,
          ),

          // Bottom Driver Info Card
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: GestureDetector(
              onTap: _showTripDetails,
              child: Container(
                margin: EdgeInsets.all(4.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DriverInfoCard(
                      driverData: _driverData,
                      onCallPressed: _handleCall,
                      onMessagePressed: _handleMessage,
                    ),
                    SizedBox(height: 1.h),
                    Container(
                      width: 12.w,
                      height: 0.5.h,
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'Tap for trip details',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Chat Bottom Sheet
          if (_isChatVisible)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _isChatVisible = false),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.5),
                  child: GestureDetector(
                    onTap: () {}, // Prevent closing when tapping on sheet
                    child: ChatBottomSheet(
                      messages: _chatMessages,
                      onSendMessage: _sendMessage,
                      onClose: () => setState(() => _isChatVisible = false),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
