import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/connectivity_status_widget.dart';
import './widgets/driver_info_card_widget.dart';
import './widgets/ride_booking_sheet_widget.dart';
import './widgets/search_bar_widget.dart';

class PassengerHome extends StatefulWidget {
  const PassengerHome({Key? key}) : super(key: key);

  @override
  State<PassengerHome> createState() => _PassengerHomeState();
}

class _PassengerHomeState extends State<PassengerHome>
    with TickerProviderStateMixin {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  Set<Marker> _markers = {};
  Map<String, dynamic>? _selectedDriver;
  bool _showDriverInfo = false;
  bool _showBookingSheet = false;
  bool _isConnected = true;
  String _connectionType = 'wifi';
  int _selectedTabIndex = 0;
  String _searchQuery = '';
  List<Map<String, dynamic>> _filteredDrivers = [];
  late TabController _tabController;

  // Mock driver data
  final List<Map<String, dynamic>> _mockDrivers = [
    {
      "id": "driver_001",
      "name": "Michael Rodriguez",
      "avatar":
          "https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png",
      "rating": 4.8,
      "vehicleType": "car",
      "vehicleModel": "Toyota Camry 2020",
      "plateNumber": "ABC 1234",
      "status": "available",
      "eta": "3 min",
      "latitude": 37.7849,
      "longitude": -122.4094,
      "fare": "\$8-12"
    },
    {
      "id": "driver_002",
      "name": "Sarah Johnson",
      "avatar":
          "https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png",
      "rating": 4.9,
      "vehicleType": "bike",
      "vehicleModel": "Honda CBR 150R",
      "plateNumber": "XYZ 5678",
      "status": "busy",
      "eta": "7 min",
      "latitude": 37.7849,
      "longitude": -122.4074,
      "fare": "\$5-8"
    },
    {
      "id": "driver_003",
      "name": "David Chen",
      "avatar":
          "https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png",
      "rating": 4.7,
      "vehicleType": "auto",
      "vehicleModel": "Bajaj Auto Rickshaw",
      "plateNumber": "DEF 9012",
      "status": "available",
      "eta": "5 min",
      "latitude": 37.7829,
      "longitude": -122.4084,
      "fare": "\$6-10"
    },
    {
      "id": "driver_004",
      "name": "Emma Wilson",
      "avatar":
          "https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png",
      "rating": 4.6,
      "vehicleType": "car",
      "vehicleModel": "Honda Civic 2019",
      "plateNumber": "GHI 3456",
      "status": "available",
      "eta": "4 min",
      "latitude": 37.7869,
      "longitude": -122.4104,
      "fare": "\$15-20"
    },
    {
      "id": "driver_005",
      "name": "James Brown",
      "avatar":
          "https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png",
      "rating": 4.5,
      "vehicleType": "bike",
      "vehicleModel": "Yamaha R15 V3",
      "plateNumber": "JKL 7890",
      "status": "offline",
      "eta": "N/A",
      "latitude": 37.7839,
      "longitude": -122.4064,
      "fare": "\$5-8"
    }
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _filteredDrivers = List.from(_mockDrivers);
    _initializeApp();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    await _checkConnectivity();
    await _getCurrentLocation();
    await _loadDriverMarkers();
    _startLocationUpdates();
    _startConnectivityMonitoring();
  }

  Future<void> _checkConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      _isConnected = connectivityResult.isNotEmpty && !connectivityResult.contains(ConnectivityResult.none);
      _connectionType = connectivityResult.isNotEmpty ? connectivityResult.first.name : 'none';
    });
  }

  void _startConnectivityMonitoring() {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      setState(() {
        _isConnected = results.isNotEmpty && !results.contains(ConnectivityResult.none);
        _connectionType = results.isNotEmpty ? results.first.name : 'none';
      });

      if (_isConnected) {
        _refreshDriverLocations();
      }
    });
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
      });

      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLng(
            LatLng(position.latitude, position.longitude),
          ),
        );
      }
    } catch (e) {
      // Handle error silently
    }
  }

  void _startLocationUpdates() {
    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) {
      setState(() {
        _currentPosition = position;
      });
    });
  }

  Future<void> _loadDriverMarkers() async {
    Set<Marker> markers = {};

    // Add current location marker
    if (_currentPosition != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position:
              LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'Your Location'),
        ),
      );
    }

    // Add driver markers
    for (var driver in _filteredDrivers) {
      final double lat = (driver['latitude'] as num).toDouble();
      final double lng = (driver['longitude'] as num).toDouble();

      markers.add(
        Marker(
          markerId: MarkerId(driver['id'] as String),
          position: LatLng(lat, lng),
          onTap: () => _onDriverMarkerTapped(driver),
          icon: await _createCustomMarkerIcon(driver),
        ),
      );
    }

    setState(() {
      _markers = markers;
    });
  }

  Future<BitmapDescriptor> _createCustomMarkerIcon(
      Map<String, dynamic> driver) async {
    final String status =
        (driver['status'] as String? ?? 'offline').toLowerCase();

    switch (status) {
      case 'available':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      case 'busy':
        return BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange);
      case 'offline':
      default:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
    }
  }

  void _onDriverMarkerTapped(Map<String, dynamic> driver) {
    HapticFeedback.lightImpact();
    setState(() {
      _selectedDriver = driver;
      _showDriverInfo = true;
      _showBookingSheet = false;
    });
  }

  void _onMapTapped(LatLng position) {
    setState(() {
      _showDriverInfo = false;
      _showBookingSheet = false;
      _selectedDriver = null;
    });
  }

  void _onMapLongPressed(LatLng position) {
    HapticFeedback.mediumImpact();
    _showCustomPickupDialog(position);
  }

  void _showCustomPickupDialog(LatLng position) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Set Pickup Location',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Set pickup location at ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}?',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _setCustomPickupLocation(position);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _setCustomPickupLocation(LatLng position) {
    setState(() {
      _currentPosition = Position(
        latitude: position.latitude,
        longitude: position.longitude,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
    });
    _loadDriverMarkers();
  }

  Future<void> _refreshDriverLocations() async {
    HapticFeedback.lightImpact();

    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    // Update driver locations with slight variations
    for (var driver in _mockDrivers) {
      final double currentLat = (driver['latitude'] as num).toDouble();
      final double currentLng = (driver['longitude'] as num).toDouble();

      // Add small random movement
      driver['latitude'] = currentLat +
          (0.001 * (0.5 - (DateTime.now().millisecond % 1000) / 1000));
      driver['longitude'] =
          currentLng + (0.001 * (0.5 - (DateTime.now().second % 60) / 60));
    }

    _applySearchFilter();
    await _loadDriverMarkers();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applySearchFilter();
  }

  void _applySearchFilter() {
    setState(() {
      if (_searchQuery.isEmpty) {
        _filteredDrivers = List.from(_mockDrivers);
      } else {
        _filteredDrivers = _mockDrivers.where((driver) {
          final name = (driver['name'] as String).toLowerCase();
          final vehicleType = (driver['vehicleType'] as String).toLowerCase();
          final vehicleModel = (driver['vehicleModel'] as String).toLowerCase();
          final query = _searchQuery.toLowerCase();

          return name.contains(query) ||
              vehicleType.contains(query) ||
              vehicleModel.contains(query);
        }).toList();
      }
    });
    _loadDriverMarkers();
  }

  void _onFilterPressed() {
    _showFilterBottomSheet();
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Filter Drivers',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Vehicle Type',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2.h),
            Wrap(
              spacing: 2.w,
              runSpacing: 1.h,
              children: ['All', 'Car', 'Bike', 'Auto']
                  .map(
                    (type) => FilterChip(
                      label: Text(type),
                      selected: false,
                      onSelected: (selected) {
                        Navigator.pop(context);
                      },
                    ),
                  )
                  .toList(),
            ),
            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }

  void _onBookRide() {
    setState(() {
      _showDriverInfo = false;
      _showBookingSheet = true;
    });
  }

  void _onBookNow() {
    Navigator.pop(context);
    Navigator.pushNamed(context, '/live-trip-tracking');
  }

  void _onTabChanged(int index) {
    setState(() {
      _selectedTabIndex = index;
    });

    switch (index) {
      case 0:
        // Home - already here
        break;
      case 1:
        Navigator.pushNamed(context, '/live-trip-tracking');
        break;
      case 2:
        Navigator.pushNamed(context, '/driver-profile-settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Google Maps
          _currentPosition != null
              ? GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(
                      _currentPosition!.latitude,
                      _currentPosition!.longitude,
                    ),
                    zoom: 15.0,
                  ),
                  markers: _markers,
                  onMapCreated: (GoogleMapController controller) {
                    _mapController = controller;
                  },
                  onTap: _onMapTapped,
                  onLongPress: _onMapLongPressed,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                )
              : Container(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Loading map...',
                          style: AppTheme.lightTheme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),

          // Connectivity Status
          ConnectivityStatusWidget(
            isConnected: _isConnected,
            connectionType: _connectionType,
          ),

          // Search Bar
          Positioned(
            top: MediaQuery.of(context).padding.top + 1.h,
            left: 0,
            right: 0,
            child: SearchBarWidget(
              onSearch: _onSearchChanged,
              onFilter: _onFilterPressed,
            ),
          ),

          // Map Controls
          Positioned(
            right: 4.w,
            bottom: 25.h,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: "refresh",
                  mini: true,
                  onPressed: _refreshDriverLocations,
                  backgroundColor: AppTheme.lightTheme.colorScheme.surface,
                  child: CustomIconWidget(
                    iconName: 'refresh',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 5.w,
                  ),
                ),
                SizedBox(height: 2.h),
                FloatingActionButton(
                  heroTag: "location",
                  mini: true,
                  onPressed: _getCurrentLocation,
                  backgroundColor: AppTheme.lightTheme.colorScheme.surface,
                  child: CustomIconWidget(
                    iconName: 'my_location',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 5.w,
                  ),
                ),
              ],
            ),
          ),

          // Driver Info Card
          if (_showDriverInfo && _selectedDriver != null)
            Positioned(
              bottom: 15.h,
              left: 4.w,
              right: 4.w,
              child: DriverInfoCardWidget(
                driver: _selectedDriver!,
                onBookRide: _onBookRide,
                onClose: () {
                  setState(() {
                    _showDriverInfo = false;
                    _selectedDriver = null;
                  });
                },
              ),
            ),

          // Ride Booking Sheet
          if (_showBookingSheet)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: RideBookingSheetWidget(
                initialPickupLocation: _currentPosition != null
                    ? '${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}'
                    : 'Current Location',
                onBookNow: _onBookNow,
                onClose: () {
                  setState(() {
                    _showBookingSheet = false;
                  });
                },
              ),
            ),
        ],
      ),

      // Bottom Navigation
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: TabBar(
            controller: _tabController,
            onTap: _onTabChanged,
            indicatorColor: AppTheme.lightTheme.colorScheme.primary,
            labelColor: AppTheme.lightTheme.colorScheme.primary,
            unselectedLabelColor:
                AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            tabs: [
              Tab(
                icon: CustomIconWidget(
                  iconName: 'home',
                  color: _selectedTabIndex == 0
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
                text: 'Home',
              ),
              Tab(
                icon: CustomIconWidget(
                  iconName: 'directions',
                  color: _selectedTabIndex == 1
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
                text: 'Trips',
              ),
              Tab(
                icon: CustomIconWidget(
                  iconName: 'account_circle',
                  color: _selectedTabIndex == 2
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
                text: 'Account',
              ),
            ],
          ),
        ),
      ),
    );
  }
}