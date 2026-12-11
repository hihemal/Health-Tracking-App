
import 'dart:math' as math;

import '../../models/bp_trend_result.dart';

class BpTrendAnalyzer {
  static const int minimumReadings = 12;
  static const int minimumHistoryDays = 30;
  static const int analysisWindowDays = 90;

  BpTrendResult analyze(
    List<Map<String, dynamic>> records, {
    DateTime? now,
  }) {
    final referenceDate = now ?? DateTime.now();
    final windowStart = referenceDate.subtract(
      const Duration(days: analysisWindowDays),
    );

    final readings = <_BpReading>[];

    for (final record in records) {
      final date = DateTime.tryParse(
        record['recorded_at']?.toString() ?? '',
      );

      final systolic = _toDouble(record['value']);
      final diastolic = _toDouble(record['secondary_value']);

      if (date == null ||
          systolic == null ||
          diastolic == null) {
        continue;
      }

      if (date.isBefore(windowStart) ||
          date.isAfter(referenceDate) ||
          systolic <= 0 ||
          diastolic <= 0 ||
          systolic <= diastolic) {
        continue;
      }

      readings.add(
        _BpReading(
          date: date,
          systolic: systolic,
          diastolic: diastolic,
        ),
      );
    }

    readings.sort((a, b) => a.date.compareTo(b.date));

    final insufficient = readings.length < minimumReadings ||
        readings.isEmpty ||
        readings.last.date
                .difference(readings.first.date)
                .inDays <
            minimumHistoryDays;

    if (insufficient) {
      return _insufficientResult(readings);
    }

    final systolicValues =
        readings.map((r) => r.systolic).toList();

    final diastolicValues =
        readings.map((r) => r.diastolic).toList();

    final averageSystolic = _average(systolicValues);
    final averageDiastolic = _average(diastolicValues);

   final minimumSystolic =
    systolicValues.reduce((a, b) => a < b ? a : b);

final maximumSystolic =
    systolicValues.reduce((a, b) => a > b ? a : b);
    final firstDate = readings.first.date;

    // Convert each measurement date into weeks since
    // the first measurement.
    final x = readings.map((r) {
      return r.date.difference(firstDate).inMinutes /
          (60 * 24 * 7);
    }).toList();

    final systolicRegression =
        _regression(x, systolicValues);

    final diastolicRegression =
        _regression(x, diastolicValues);

    final residualVariability =
        systolicRegression.residualStandardDeviation;

    final direction = _classify(
      systolicRegression.slope,
      diastolicRegression.slope,
      residualVariability,
    );

    return BpTrendResult(
      direction: direction,
      readingCount: readings.length,
      averageSystolic: averageSystolic,
      averageDiastolic: averageDiastolic,
      minimumSystolic: minimumSystolic,
      maximumSystolic: maximumSystolic,
      systolicChangePerWeek: systolicRegression.slope,
      diastolicChangePerWeek: diastolicRegression.slope,
      systolicResidualVariability: residualVariability,
      firstReading: firstDate,
      lastReading: readings.last.date,
      explanation: _explanation(
        direction,
        systolicRegression.slope,
        residualVariability,
      ),
    );
  }

  BpTrendDirection _classify(
    double systolicSlope,
    double diastolicSlope,
    double residualVariability,
  ) {
    // High variation around the overall trend indicates
    // a fluctuating pattern.
    if (residualVariability >= 7.5) {
      return BpTrendDirection.fluctuating;
    }

    if (systolicSlope >= 1.0 ||
        diastolicSlope >= 0.5) {
      return BpTrendDirection.rising;
    }

    if (systolicSlope <= -1.0 ||
        diastolicSlope <= -0.5) {
      return BpTrendDirection.falling;
    }

    return BpTrendDirection.stable;
  }

  _RegressionResult _regression(
    List<double> x,
    List<double> y,
  ) {
    final meanX = _average(x);
    final meanY = _average(y);

    var numerator = 0.0;
    var denominator = 0.0;

    for (var i = 0; i < x.length; i++) {
      numerator += (x[i] - meanX) * (y[i] - meanY);
     final difference = x[i] - meanX;
denominator += difference * difference;
    }

    final slope = denominator == 0
        ? 0.0
        : numerator / denominator;

    final intercept = meanY - slope * meanX;

    final squaredResiduals = <double>[];

    for (var i = 0; i < x.length; i++) {
      final predicted = intercept + slope * x[i];
      final residual = y[i] - predicted;

      squaredResiduals.add(residual * residual);
    }

    final variance = squaredResiduals.reduce((a, b) => a + b) /
        squaredResiduals.length;

    return _RegressionResult(
      slope: slope,
      residualStandardDeviation: math.sqrt(variance),
    );
  }

  double _average(List<double> values) {
    if (values.isEmpty) return 0;

    return values.reduce((a, b) => a + b) / values.length;
  }

  double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();

    return double.tryParse(value?.toString() ?? '');
  }

  String _explanation(
    BpTrendDirection direction,
    double slope,
    double variability,
  ) {
    switch (direction) {
      case BpTrendDirection.rising:
        return 'Blood pressure measurements show an upward trend. '
            'Continue monitoring and consider discussing the pattern '
            'with a healthcare professional.';

      case BpTrendDirection.falling:
        return 'Blood pressure measurements show a downward trend. '
            'Continue monitoring and review the readings in context.';

      case BpTrendDirection.stable:
        return 'Blood pressure measurements are relatively stable '
            'over the analyzed period. Continue routine monitoring.';

      case BpTrendDirection.fluctuating:
        return 'Blood pressure measurements vary considerably around '
            'their overall trend. Review measurement consistency '
            'and discuss repeated fluctuations with a healthcare professional.';

      case BpTrendDirection.insufficientData:
        return 'There are not enough valid measurements across '
            'a sufficiently long period to assess a reliable trend.';
    }
  }

  BpTrendResult _insufficientResult(
    List<_BpReading> readings,
  ) {
    final dates = readings.map((r) => r.date).toList();

    final systolic = readings.map((r) => r.systolic).toList();
    final diastolic = readings.map((r) => r.diastolic).toList();

    final firstDate = dates.isEmpty
        ? DateTime.now()
        : dates.first;

    final lastDate = dates.isEmpty
        ? DateTime.now()
        : dates.last;

    return BpTrendResult(
      direction: BpTrendDirection.insufficientData,
      readingCount: readings.length,
      averageSystolic: _average(systolic),
      averageDiastolic: _average(diastolic),
      minimumSystolic: systolic.isEmpty
          ? 0
          : systolic.reduce((a, b) => a < b ? a : b),
      maximumSystolic: systolic.isEmpty
          ? 0
          : systolic.reduce((a, b) => a > b ? a : b),
      systolicChangePerWeek: 0,
      diastolicChangePerWeek: 0,
      systolicResidualVariability: 0,
      firstReading: firstDate,
      lastReading: lastDate,
      explanation: 'Not enough valid readings or historical '
          'coverage to assess a reliable trend.',
    );
  }
}

class _BpReading {
  final DateTime date;
  final double systolic;
  final double diastolic;

  const _BpReading({
    required this.date,
    required this.systolic,
    required this.diastolic,
  });
}

class _RegressionResult {
  final double slope;
  final double residualStandardDeviation;

  const _RegressionResult({
    required this.slope,
    required this.residualStandardDeviation,
  });
}
