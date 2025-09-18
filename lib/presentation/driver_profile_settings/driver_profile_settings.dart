import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/account_status_widget.dart';
import './widgets/notification_preferences_widget.dart';
import './widgets/personal_info_section_widget.dart';
import './widgets/preferences_section_widget.dart';
import './widgets/profile_header_widget.dart';
import './widgets/security_settings_widget.dart';
import './widgets/vehicle_details_widget.dart';

class DriverProfileSettings extends StatefulWidget {
  const DriverProfileSettings({Key? key}) : super(key: key);

  @override
  State<DriverProfileSettings> createState() => _DriverProfileSettingsState();
}

class _DriverProfileSettingsState extends State<DriverProfileSettings> {
  final ImagePicker _imagePicker = ImagePicker();

  // Mock driver data
  final Map<String, dynamic> _driverData = {
    "id": "DRV001",
    "name": "Michael Rodriguez",
    "phone": "+1 (555) 123-4567",
    "email": "michael.rodriguez@fleettracker.com",
    "emergencyContact": "+1 (555) 987-6543",
    "photo":
        "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400&fit=crop&crop=face",
    "rating": 4.8,
    "isVerified": true,
    "vehicle": {
      "licensePlate": "ABC-1234",
      "make": "Toyota",
      "model": "Camry",
      "color": "Silver",
      "insuranceStatus": "Active"
    },
    "preferences": {
      "locationInterval": 20.0,
      "batteryOptimization": true,
      "dataUsageControl": false
    },
    "security": {"biometricEnabled": true, "twoFactorEnabled": false},
    "notifications": {
      "tripAlerts": true,
      "earningsUpdates": true,
      "promotionalMessages": false
    },
    "accountStatus": {
      "verificationLevel": "Verified",
      "licenseExpiry": "2025-12-15",
      "insuranceExpiry": "2025-06-30",
      "backgroundCheckStatus": "Passed"
    }
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Profile Settings',
          style: AppTheme.lightTheme.appBarTheme.titleTextStyle,
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 6.w,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        elevation: AppTheme.lightTheme.appBarTheme.elevation,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(4.w),
        child: Column(
          children: [
            ProfileHeaderWidget(
              driverName: (_driverData["name"] as String),
              driverPhoto: (_driverData["photo"] as String),
              rating: (_driverData["rating"] as double),
              isVerified: (_driverData["isVerified"] as bool),
              onPhotoTap: _changeProfilePhoto,
            ),
            SizedBox(height: 3.h),
            PersonalInfoSectionWidget(
              name: (_driverData["name"] as String),
              phone: (_driverData["phone"] as String),
              email: (_driverData["email"] as String),
              emergencyContact: (_driverData["emergencyContact"] as String),
              onNameChanged: (value) => _updateDriverData("name", value),
              onPhoneChanged: (value) => _updateDriverData("phone", value),
              onEmailChanged: (value) => _updateDriverData("email", value),
              onEmergencyContactChanged: (value) =>
                  _updateDriverData("emergencyContact", value),
            ),
            SizedBox(height: 3.h),
            VehicleDetailsWidget(
              licensePlate: ((_driverData["vehicle"]
                  as Map<String, dynamic>)["licensePlate"] as String),
              vehicleMake: ((_driverData["vehicle"]
                  as Map<String, dynamic>)["make"] as String),
              vehicleModel: ((_driverData["vehicle"]
                  as Map<String, dynamic>)["model"] as String),
              vehicleColor: ((_driverData["vehicle"]
                  as Map<String, dynamic>)["color"] as String),
              insuranceStatus: ((_driverData["vehicle"]
                  as Map<String, dynamic>)["insuranceStatus"] as String),
              onUpdateVehicle: _updateVehicleDetails,
            ),
            SizedBox(height: 3.h),
            PreferencesSectionWidget(
              locationInterval: ((_driverData["preferences"]
                  as Map<String, dynamic>)["locationInterval"] as double),
              batteryOptimization: ((_driverData["preferences"]
                  as Map<String, dynamic>)["batteryOptimization"] as bool),
              dataUsageControl: ((_driverData["preferences"]
                  as Map<String, dynamic>)["dataUsageControl"] as bool),
              onLocationIntervalChanged: (value) =>
                  _updatePreference("locationInterval", value),
              onBatteryOptimizationChanged: (value) =>
                  _updatePreference("batteryOptimization", value),
              onDataUsageControlChanged: (value) =>
                  _updatePreference("dataUsageControl", value),
            ),
            SizedBox(height: 3.h),
            SecuritySettingsWidget(
              biometricEnabled: ((_driverData["security"]
                  as Map<String, dynamic>)["biometricEnabled"] as bool),
              twoFactorEnabled: ((_driverData["security"]
                  as Map<String, dynamic>)["twoFactorEnabled"] as bool),
              onChangePassword: _changePassword,
              onBiometricChanged: (value) =>
                  _updateSecurity("biometricEnabled", value),
              onTwoFactorChanged: (value) =>
                  _updateSecurity("twoFactorEnabled", value),
            ),
            SizedBox(height: 3.h),
            NotificationPreferencesWidget(
              tripAlerts: ((_driverData["notifications"]
                  as Map<String, dynamic>)["tripAlerts"] as bool),
              earningsUpdates: ((_driverData["notifications"]
                  as Map<String, dynamic>)["earningsUpdates"] as bool),
              promotionalMessages: ((_driverData["notifications"]
                  as Map<String, dynamic>)["promotionalMessages"] as bool),
              onTripAlertsChanged: (value) =>
                  _updateNotification("tripAlerts", value),
              onEarningsUpdatesChanged: (value) =>
                  _updateNotification("earningsUpdates", value),
              onPromotionalMessagesChanged: (value) =>
                  _updateNotification("promotionalMessages", value),
            ),
            SizedBox(height: 3.h),
            AccountStatusWidget(
              verificationLevel: ((_driverData["accountStatus"]
                  as Map<String, dynamic>)["verificationLevel"] as String),
              licenseExpiry: ((_driverData["accountStatus"]
                  as Map<String, dynamic>)["licenseExpiry"] as String),
              insuranceExpiry: ((_driverData["accountStatus"]
                  as Map<String, dynamic>)["insuranceExpiry"] as String),
              backgroundCheckStatus: ((_driverData["accountStatus"]
                  as Map<String, dynamic>)["backgroundCheckStatus"] as String),
            ),
            SizedBox(height: 4.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _logout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.lightTheme.colorScheme.error,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                ),
                child: Text(
                  'Logout',
                  style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Future<void> _changeProfilePhoto() async {
    try {
      final PermissionStatus permission = await Permission.camera.request();
      if (!permission.isGranted) {
        _showErrorSnackBar(
            'Camera permission is required to change profile photo');
        return;
      }

      showModalBottomSheet(
        context: context,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(4.w)),
        ),
        builder: (context) => Container(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Change Profile Photo',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 3.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildPhotoOption(
                    'Camera',
                    Icons.camera_alt,
                    () => _pickImage(ImageSource.camera),
                  ),
                  _buildPhotoOption(
                    'Gallery',
                    Icons.photo_library,
                    () => _pickImage(ImageSource.gallery),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      );
    } catch (e) {
      _showErrorSnackBar('Failed to access camera');
    }
  }

  Widget _buildPhotoOption(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(3.w),
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(3.w),
        ),
        child: Column(
          children: [
            CustomIconWidget(
              iconName: icon.toString().split('.').last,
              color: AppTheme.lightTheme.primaryColor,
              size: 8.w,
            ),
            SizedBox(height: 1.h),
            Text(
              title,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      Navigator.pop(context);
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _driverData["photo"] = image.path;
        });
        _showSuccessSnackBar('Profile photo updated successfully');
      }
    } catch (e) {
      _showErrorSnackBar('Failed to update profile photo');
    }
  }

  void _updateDriverData(String key, String value) {
    setState(() {
      _driverData[key] = value;
    });
  }

  void _updatePreference(String key, dynamic value) {
    setState(() {
      (_driverData["preferences"] as Map<String, dynamic>)[key] = value;
    });
  }

  void _updateSecurity(String key, bool value) {
    setState(() {
      (_driverData["security"] as Map<String, dynamic>)[key] = value;
    });
  }

  void _updateNotification(String key, bool value) {
    setState(() {
      (_driverData["notifications"] as Map<String, dynamic>)[key] = value;
    });
  }

  void _updateVehicleDetails() {
    Navigator.pushNamed(context, '/vehicle-update');
  }

  void _changePassword() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Change Password',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Current Password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            SizedBox(height: 2.h),
            TextField(
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New Password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            SizedBox(height: 2.h),
            TextField(
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSuccessSnackBar('Password updated successfully');
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Logout',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/splash-screen',
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.error,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
