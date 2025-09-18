import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class AccountStatusWidget extends StatelessWidget {
  final String verificationLevel;
  final String licenseExpiry;
  final String insuranceExpiry;
  final String backgroundCheckStatus;

  const AccountStatusWidget({
    Key? key,
    required this.verificationLevel,
    required this.licenseExpiry,
    required this.insuranceExpiry,
    required this.backgroundCheckStatus,
  }) : super(key: key);

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
      case 'active':
      case 'passed':
        return AppTheme.lightTheme.colorScheme.tertiary;
      case 'pending':
      case 'expiring soon':
        return AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.8);
      case 'expired':
      case 'failed':
        return AppTheme.lightTheme.colorScheme.error;
      default:
        return AppTheme.lightTheme.colorScheme.onSurfaceVariant;
    }
  }

  bool _isExpiringSoon(String expiryDate) {
    try {
      final expiry = DateTime.parse(expiryDate);
      final now = DateTime.now();
      final difference = expiry.difference(now).inDays;
      return difference <= 30 && difference > 0;
    } catch (e) {
      return false;
    }
  }

  bool _isExpired(String expiryDate) {
    try {
      final expiry = DateTime.parse(expiryDate);
      final now = DateTime.now();
      return expiry.isBefore(now);
    } catch (e) {
      return false;
    }
  }

  String _getExpiryStatus(String expiryDate) {
    if (_isExpired(expiryDate)) {
      return 'Expired';
    } else if (_isExpiringSoon(expiryDate)) {
      return 'Expiring Soon';
    } else {
      return 'Active';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(3.w),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'account_circle',
                color: AppTheme.lightTheme.primaryColor,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Text(
                'Account Status',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildStatusRow(
            'Verification Level',
            verificationLevel,
            Icons.verified_outlined,
            _getStatusColor(verificationLevel),
          ),
          SizedBox(height: 2.h),
          _buildStatusRow(
            'Driver License',
            '${_getExpiryStatus(licenseExpiry)} (Expires: $licenseExpiry)',
            Icons.credit_card_outlined,
            _getStatusColor(_getExpiryStatus(licenseExpiry)),
          ),
          SizedBox(height: 2.h),
          _buildStatusRow(
            'Insurance',
            '${_getExpiryStatus(insuranceExpiry)} (Expires: $insuranceExpiry)',
            Icons.security_outlined,
            _getStatusColor(_getExpiryStatus(insuranceExpiry)),
          ),
          SizedBox(height: 2.h),
          _buildStatusRow(
            'Background Check',
            backgroundCheckStatus,
            Icons.fact_check_outlined,
            _getStatusColor(backgroundCheckStatus),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(
    String label,
    String value,
    IconData icon,
    Color statusColor,
  ) {
    return Row(
      children: [
        CustomIconWidget(
          iconName: icon.toString().split('.').last,
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          size: 5.w,
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                value,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
