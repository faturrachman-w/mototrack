class MotoCalculator {
  /// Menghitung efisiensi bensin (km/L) dari dua pengisian full tank
  static double calculateEfficiency({
    required double currentOdometer,
    required double previousOdometer,
    required double liters,
  }) {
    final distance = currentOdometer - previousOdometer;
    if (distance <= 0 || liters <= 0) return 0;
    return distance / liters;
  }

  /// Menghitung progress servis (0.0 sampai 1.0)
  static double serviceProgress({
    required double currentOdometer,
    required double lastServiceKm,
    required double intervalKm,
  }) {
    if (intervalKm <= 0) return 0;
    final used = currentOdometer - lastServiceKm;
    return (used / intervalKm).clamp(0.0, 1.0);
  }
}