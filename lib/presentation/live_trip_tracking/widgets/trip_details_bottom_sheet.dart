import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TripDetailsBottomSheet extends StatelessWidget {
  final Map<String, dynamic> tripData;
  final VoidCallback onClose;

  const TripDetailsBottomSheet({
    Key? key,
    required this.tripData,
    required this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 2.h),
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Trip Details',
                  style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          Divider(
            color: AppTheme.lightTheme.colorScheme.outline,
            height: 1,
          ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection('Trip Information', [
                    _buildDetailRow(
                        'Trip ID', (tripData["tripId"] as String?) ?? "N/A"),
                    _buildDetailRow('Booking Time',
                        (tripData["bookingTime"] as String?) ?? "N/A"),
                    _buildDetailRow('Trip Type',
                        (tripData["tripType"] as String?) ?? "Standard"),
                  ]),
                  SizedBox(height: 3.h),
                  _buildSection('Route Details', [
                    _buildLocationRow(
                        'Pickup',
                        (tripData["pickup"] as String?) ?? "Unknown Location",
                        'location_on'),
                    _buildLocationRow(
                        'Destination',
                        (tripData["destination"] as String?) ??
                            "Unknown Location",
                        'flag'),
                    _buildDetailRow('Distance',
                        "${(tripData["distance"] as double?)?.toStringAsFixed(1) ?? "0.0"} km"),
                    _buildDetailRow('Estimated Duration',
                        (tripData["estimatedDuration"] as String?) ?? "N/A"),
                  ]),
                  SizedBox(height: 3.h),
                  _buildSection('Fare Breakdown', [
                    _buildDetailRow('Base Fare',
                        "\$${(tripData["baseFare"] as double?)?.toStringAsFixed(2) ?? "0.00"}"),
                    _buildDetailRow('Distance Charge',
                        "\$${(tripData["distanceCharge"] as double?)?.toStringAsFixed(2) ?? "0.00"}"),
                    _buildDetailRow('Time Charge',
                        "\$${(tripData["timeCharge"] as double?)?.toStringAsFixed(2) ?? "0.00"}"),
                    _buildDetailRow('Service Fee',
                        "\$${(tripData["serviceFee"] as double?)?.toStringAsFixed(2) ?? "0.00"}"),
                    const Divider(),
                    _buildDetailRow('Total Fare',
                        "\$${(tripData["totalFare"] as double?)?.toStringAsFixed(2) ?? "0.00"}",
                        isTotal: true),
                  ]),
                  SizedBox(height: 3.h),
                  _buildSection('Payment Method', [
                    _buildPaymentRow(
                        (tripData["paymentMethod"] as String?) ?? "Cash"),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
        ),
        SizedBox(height: 1.h),
        Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
            ),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
              color: isTotal
                  ? AppTheme.lightTheme.colorScheme.onSurface
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              color: isTotal
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow(String label, String location, String iconName) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 20,
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  location,
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentRow(String paymentMethod) {
    return Row(
      children: [
        CustomIconWidget(
          iconName:
              paymentMethod.toLowerCase() == 'cash' ? 'money' : 'credit_card',
          color: AppTheme.lightTheme.colorScheme.primary,
          size: 20,
        ),
        SizedBox(width: 2.w),
        Text(
          paymentMethod,
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
