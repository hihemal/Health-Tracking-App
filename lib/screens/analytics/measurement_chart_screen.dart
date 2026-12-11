import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../models/bp_trend_result.dart';
import '../../services/analytics/bp_trend_analyzer.dart';
import '../../services/analytics/health_record_service.dart';
import '../../utils/health_stats.dart';
import '../../widgets/health_line_chart.dart';

class MeasurementChartScreen extends StatelessWidget {
  final String recordType;
  final String title;
  final String unit;

  const MeasurementChartScreen({
    super.key,
    required this.recordType,
    required this.title,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FA),
      appBar: AppBar(title: Text(title), backgroundColor: Colors.white),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: HealthRecordService().getRecords(recordType),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final records = snapshot.data ?? [];

          if (records.isEmpty) {
            return const Center(child: Text('No records available yet.'));
          }

          final values = records
              .map((r) => (r['value'] as num).toDouble())
              .toList();

          final spots = values
              .asMap()
              .entries
              .map((e) => FlSpot(e.key.toDouble(), e.value))
              .toList();

          final secondarySpots = records
              .asMap()
              .entries
              .where((e) => e.value['secondary_value'] != null)
              .map(
                (e) => FlSpot(
                  e.key.toDouble(),
                  (e.value['secondary_value'] as num).toDouble(),
                ),
              )
              .toList();

          final isBloodPressure = recordType == 'blood_pressure';

          final BpTrendResult? bpTrend = isBloodPressure
              ? BpTrendAnalyzer().analyze(records)
              : null;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (isBloodPressure && bpTrend != null) ...[
                _buildBpTrendCard(bpTrend),
                const SizedBox(height: 16),
              ],

              // Measurement Trend Chart
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Measurement Trend',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      HealthLineChart(
                        primarySpots: spots,
                        secondarySpots: secondarySpots,
                        showSecondary:
                            isBloodPressure && secondarySpots.isNotEmpty,
                      ),
                      if (isBloodPressure) ...[
                        const SizedBox(height: 12),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '● Systolic  ',
                              style: TextStyle(color: Colors.teal),
                            ),
                            Text(
                              '● Diastolic',
                              style: TextStyle(color: Colors.orange),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Existing Statistics
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Statistics',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _statRow('Average', HealthStats.average(values), unit),
                      _statRow('Minimum', HealthStats.minimum(values), unit),
                      _statRow('Maximum', HealthStats.maximum(values), unit),
                      _statRow('Total records', values.length.toDouble(), ''),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // BP Trend Intelligence Card
  Widget _buildBpTrendCard(BpTrendResult result) {
    final direction = result.direction;

    final Color statusColor;
    final String statusText;

    switch (direction) {
      case BpTrendDirection.rising:
        statusColor = Colors.orange;
        statusText = 'Rising Trend';
        break;

      case BpTrendDirection.falling:
        statusColor = Colors.blue;
        statusText = 'Falling Trend';
        break;

      case BpTrendDirection.stable:
        statusColor = Colors.green;
        statusText = 'Stable Trend';
        break;

      case BpTrendDirection.fluctuating:
        statusColor = Colors.deepOrange;
        statusText = 'Fluctuating Trend';
        break;

      case BpTrendDirection.insufficientData:
        statusColor = Colors.grey;
        statusText = 'Insufficient Data';
        break;
    }

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'BP Trend Intelligence',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _trendValue(
                    'Average Systolic',
                    result.averageSystolic,
                  ),
                ),
                Expanded(
                  child: _trendValue(
                    'Average Diastolic',
                    result.averageDiastolic,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            if (result.hasEnoughData) ...[
              const Divider(),
              const SizedBox(height: 8),

              const Text(
                'Weekly Trend Changes',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),

              const SizedBox(height: 8),

              _trendDetail(
                'Systolic weekly change',
                result.systolicChangePerWeek,
              ),

              _trendDetail(
                'Diastolic weekly change',
                result.diastolicChangePerWeek,
              ),

              const SizedBox(height: 8),

              const Divider(),

              _trendDetail('Minimum systolic', result.minimumSystolic),

              _trendDetail('Maximum systolic', result.maximumSystolic),
            ],

            const SizedBox(height: 12),

            Text(
              result.explanation,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),

            const SizedBox(height: 12),

            Text(
              '${result.readingCount} valid readings analyzed',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),

            if (result.hasEnoughData) ...[
              const SizedBox(height: 4),
              Text(
                'Analysis period: '
                '${result.firstReading.toString().substring(0, 10)} '
                'to '
                '${result.lastReading.toString().substring(0, 10)}',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],

            const SizedBox(height: 12),

            const Text(
              'This feature monitors blood pressure patterns. '
              'It does not diagnose a medical condition or predict '
              'a heart attack, stroke, or other medical event. '
              'Consult a healthcare professional about concerning readings.',
              style: TextStyle(color: Colors.grey, fontSize: 12, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  // Average BP Values
  Widget _trendValue(String label, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          '${value.toStringAsFixed(1)} mmHg',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // Weekly Change Details
  Widget _trendDetail(String label, double value) {
    final sign = value > 0 ? '+' : '';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label)),
          Text(
            '$sign${value.toStringAsFixed(2)} mmHg',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // Existing Statistics Row
  Widget _statRow(String label, double value, String unit) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            '${value.toStringAsFixed(1)} $unit',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
