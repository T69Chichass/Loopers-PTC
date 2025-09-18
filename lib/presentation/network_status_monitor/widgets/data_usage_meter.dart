import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class DataUsageMeter extends StatefulWidget {
  final Map<String, dynamic> usageData;

  const DataUsageMeter({
    Key? key,
    required this.usageData,
  }) : super(key: key);

  @override
  State<DataUsageMeter> createState() => _DataUsageMeterState();
}

class _DataUsageMeterState extends State<DataUsageMeter>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              CustomIconWidget(
                iconName: 'data_usage',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  'Data Usage Monitor',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Daily'),
              Tab(text: 'Monthly'),
            ],
          ),
          SizedBox(height: 3.h),
          SizedBox(
            height: 40.h,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDailyUsage(),
                _buildMonthlyUsage(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyUsage() {
    final dailyData = widget.usageData['daily'] as Map<String, dynamic>;
    final totalUsage = (dailyData['total'] as num).toDouble();
    final mqttUsage = (dailyData['mqtt'] as num).toDouble();
    final coapUsage = (dailyData['coap'] as num).toDouble();
    final smsUsage = (dailyData['sms'] as num).toDouble();
    final compressionSavings =
        (dailyData['compressionSavings'] as num).toDouble();

    return Column(
      children: [
        // Usage Summary Cards
        Row(
          children: [
            Expanded(
              child: _buildUsageCard(
                'Total Usage',
                '${totalUsage.toStringAsFixed(1)} MB',
                AppTheme.lightTheme.colorScheme.primary,
                'cloud_download',
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: _buildUsageCard(
                'Saved',
                '${compressionSavings.toStringAsFixed(1)} MB',
                AppTheme.lightTheme.colorScheme.tertiary,
                'compress',
              ),
            ),
          ],
        ),
        SizedBox(height: 3.h),
        // Protocol Breakdown Chart
        Expanded(
          child: Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primaryContainer
                  .withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2.w),
            ),
            child: Column(
              children: [
                Text(
                  'Protocol Breakdown',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                Expanded(
                  child: PieChart(
                    PieChartData(
                      sections: [
                        PieChartSectionData(
                          value: mqttUsage,
                          title: 'MQTT\n${mqttUsage.toStringAsFixed(1)}MB',
                          color: AppTheme.lightTheme.colorScheme.primary,
                          radius: 15.w,
                          titleStyle: AppTheme.lightTheme.textTheme.labelSmall
                              ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        PieChartSectionData(
                          value: coapUsage,
                          title: 'CoAP\n${coapUsage.toStringAsFixed(1)}MB',
                          color: AppTheme.warningLight,
                          radius: 15.w,
                          titleStyle: AppTheme.lightTheme.textTheme.labelSmall
                              ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        PieChartSectionData(
                          value: smsUsage,
                          title: 'SMS\n${smsUsage.toStringAsFixed(1)}MB',
                          color: AppTheme.lightTheme.colorScheme.secondary,
                          radius: 15.w,
                          titleStyle: AppTheme.lightTheme.textTheme.labelSmall
                              ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      sectionsSpace: 2,
                      centerSpaceRadius: 8.w,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthlyUsage() {
    final monthlyData = widget.usageData['monthly'] as Map<String, dynamic>;
    final totalUsage = (monthlyData['total'] as num).toDouble();
    final limit = (monthlyData['limit'] as num).toDouble();
    final usagePercentage = (totalUsage / limit * 100).clamp(0, 100);

    return Column(
      children: [
        // Monthly Summary
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.primaryContainer
                .withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(2.w),
          ),
          child: Column(
            children: [
              Text(
                'Monthly Usage',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                '${totalUsage.toStringAsFixed(1)} MB',
                style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
              Text(
                'of ${limit.toStringAsFixed(0)} MB limit',
                style: AppTheme.lightTheme.textTheme.bodySmall,
              ),
              SizedBox(height: 2.h),
              LinearProgressIndicator(
                value: usagePercentage / 100,
                backgroundColor: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
                valueColor: AlwaysStoppedAnimation<Color>(
                  usagePercentage > 80
                      ? AppTheme.errorLight
                      : usagePercentage > 60
                          ? AppTheme.warningLight
                          : AppTheme.lightTheme.colorScheme.tertiary,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                '${usagePercentage.toStringAsFixed(1)}% used',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 3.h),
        // Weekly Trend
        Expanded(
          child: Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(2.w),
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Weekly Trend',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                Expanded(
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              const days = [
                                'Mon',
                                'Tue',
                                'Wed',
                                'Thu',
                                'Fri',
                                'Sat',
                                'Sun'
                              ];
                              if (value.toInt() >= 0 &&
                                  value.toInt() < days.length) {
                                return Text(
                                  days[value.toInt()],
                                  style:
                                      AppTheme.lightTheme.textTheme.labelSmall,
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: const [
                            FlSpot(0, 12),
                            FlSpot(1, 15),
                            FlSpot(2, 18),
                            FlSpot(3, 14),
                            FlSpot(4, 22),
                            FlSpot(5, 19),
                            FlSpot(6, 16),
                          ],
                          isCurved: true,
                          color: AppTheme.lightTheme.colorScheme.primary,
                          barWidth: 3,
                          dotData: FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppTheme.lightTheme.colorScheme.primary
                                .withValues(alpha: 0.1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUsageCard(
      String title, String value, Color color, String iconName) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: color,
            size: 6.w,
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            title,
            style: AppTheme.lightTheme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
