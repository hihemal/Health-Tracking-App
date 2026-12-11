
enum BpTrendDirection {
  rising,
  falling,
  stable,
  fluctuating,
  insufficientData,
}

class BpTrendResult {
  final BpTrendDirection direction;
  final int readingCount;
  final double averageSystolic;
  final double averageDiastolic;
  final double minimumSystolic;
  final double maximumSystolic;
  final double systolicChangePerWeek;
  final double diastolicChangePerWeek;
  final double systolicResidualVariability;
  final DateTime firstReading;
  final DateTime lastReading;
  final String explanation;

  const BpTrendResult({
    required this.direction,
    required this.readingCount,
    required this.averageSystolic,
    required this.averageDiastolic,
    required this.minimumSystolic,
    required this.maximumSystolic,
    required this.systolicChangePerWeek,
    required this.diastolicChangePerWeek,
    required this.systolicResidualVariability,
    required this.firstReading,
    required this.lastReading,
    required this.explanation,
  });

  bool get hasEnoughData =>
      direction != BpTrendDirection.insufficientData;
}
