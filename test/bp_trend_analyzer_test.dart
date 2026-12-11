
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:htrack26/models/bp_trend_result.dart';
import 'package:htrack26/services/analytics/bp_trend_analyzer.dart';

void main() {
  late BpTrendAnalyzer analyzer;

  final now = DateTime.utc(2026, 12, 12);

  setUp(() {
    analyzer = BpTrendAnalyzer();
  });

  List<Map<String, dynamic>> createRecords(String scenario) {
    return List.generate(55, (i) {
      double systolic;
      double diastolic;

      if (scenario == 'rising') {
        systolic = 118 +
            i * 0.52 +
            3 * math.sin(i * 0.55) +
            (i % 5) * 0.4;

        diastolic = 76 +
            i * 0.25 +
            2 * math.sin(i * 0.45) +
            (i % 4) * 0.3;
      } else if (scenario == 'stable') {
        systolic = 120 +
            3 * math.sin(i * 0.7) +
            (i % 3) - 1;

        diastolic = 78 +
            2 * math.sin(i * 0.61) +
            (i % 3) - 1;
      } else {
        systolic = 130 +
            13 * math.sin(i * 0.48) +
            5 * math.sin(i * 1.3);

        diastolic = 82 +
            9 * math.sin(i * 0.48 + 0.5) +
            3 * math.sin(i * 1.3);
      }

      final date = now
          .subtract(const Duration(days: 90))
          .add(
            Duration(
              minutes: (i * 90 * 24 * 60 / 54).round(),
            ),
          );

      return {
        'record_type': 'blood_pressure',
        'value': systolic.round(),
        'secondary_value': diastolic.round(),
        'unit': 'mmHg',
        'recorded_at': date.toIso8601String(),
      };
    });
  }

  test('Identifies rising BP pattern', () {
    final result = analyzer.analyze(
      createRecords('rising'),
      now: now,
    );

    expect(result.direction, BpTrendDirection.rising);
    expect(result.readingCount, 55);
    expect(result.systolicChangePerWeek, greaterThan(1));
  });

  test('Identifies stable BP pattern', () {
    final result = analyzer.analyze(
      createRecords('stable'),
      now: now,
    );

    expect(result.direction, BpTrendDirection.stable);
    expect(result.readingCount, 55);
  });

  test('Identifies fluctuating BP pattern', () {
    final result = analyzer.analyze(
      createRecords('fluctuating'),
      now: now,
    );

    expect(result.direction, BpTrendDirection.fluctuating);
  });

  test('Reports insufficient data for too few readings', () {
    final result = analyzer.analyze(
      createRecords('stable').take(5).toList(),
      now: now,
    );

    expect(
      result.direction,
      BpTrendDirection.insufficientData,
    );
  });
}
