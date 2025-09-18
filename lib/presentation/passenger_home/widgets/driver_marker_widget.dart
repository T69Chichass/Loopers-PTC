import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DriverMarkerWidget extends StatelessWidget {
  final Map<String, dynamic> driver;
  final VoidCallback onTap;

  const DriverMarkerWidget({
    Key? key,
    required this.driver,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String status =
        (driver['status'] as String? ?? 'offline').toLowerCase();
    final Color statusColor = _getStatusColor(status);
    final String vehicleType = driver['vehicleType'] as String? ?? 'car';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 12.w,
        height: 12.w,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: statusColor,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: _getVehicleIcon(vehicleType),
            color: statusColor,
            size: 6.w,
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'available':
        return AppTheme.lightTheme.colorScheme.tertiary;
      case 'busy':
        return const Color(0xFFD97706);
      case 'offline':
      default:
        return AppTheme.lightTheme.colorScheme.outline;
    }
  }

  String _getVehicleIcon(String vehicleType) {
    switch (vehicleType.toLowerCase()) {
      case 'bike':
        return 'motorcycle';
      case 'auto':
        return 'local_taxi';
      case 'car':
      default:
        return 'directions_car';
    }
  }
}
