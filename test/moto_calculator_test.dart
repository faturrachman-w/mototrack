import 'package:flutter_test/flutter_test.dart';
import 'package:mototrack/core/utils/moto_calculator.dart';

void main() {
  group('MotoCalculator', () {
    test('menghitung efisiensi BBM (km/L) dengan benar', () {
      final result = MotoCalculator.calculateEfficiency(
        currentOdometer: 12450,
        previousOdometer: 12290,
        liters: 3.88,
      );
      expect(result, closeTo(41.24, 0.01));
    });

    test('mengembalikan 0 jika liter atau jarak tidak valid', () {
      expect(
        MotoCalculator.calculateEfficiency(
          currentOdometer: 12000,
          previousOdometer: 12000,
          liters: 3.0,
        ),
        0,
      );
      expect(
        MotoCalculator.calculateEfficiency(
          currentOdometer: 12100,
          previousOdometer: 12000,
          liters: 0,
        ),
        0,
      );
    });

    test('menghitung progress servis antara 0.0 dan 1.0', () {
      final progress = MotoCalculator.serviceProgress(
        currentOdometer: 12450,
        lastServiceKm: 10600,
        intervalKm: 2000,
      );
      expect(progress, closeTo(0.925, 0.001));
    });
  });
}