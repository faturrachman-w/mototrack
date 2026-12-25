import 'package:flutter_test/flutter_test.dart';
import 'package:mototrack/core/database/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('DatabaseHelper CRUD (MT-05)', () {
    test('seed awal membuat 1 motor aktif dan 3 pengingat servis', () async {
      final vehicle = await DatabaseHelper.instance.getActiveVehicle();
      expect(vehicle, isNotNull);
      expect(vehicle!['name'], 'Honda Vario 160');

      final reminders = await DatabaseHelper.instance.getServiceReminders(
        vehicle['id'] as int,
      );
      expect(reminders.length, 3);
    });

    test('insertFuelLog menyimpan catatan bensin dan update odometer', () async {
      final vehicle = await DatabaseHelper.instance.getActiveVehicle();
      final vehicleId = vehicle!['id'] as int;

      final logId = await DatabaseHelper.instance.insertFuelLog(
        vehicleId: vehicleId,
        fuelType: 'Pertamax',
        totalPrice: 50000,
        liters: 3.88,
        odometerKm: 12600.0,
        isFullTank: true,
      );
      expect(logId, greaterThan(0));

      final logs = await DatabaseHelper.instance.getFuelLogs(vehicleId);
      expect(logs, isNotEmpty);
      expect(logs.first['fuel_type'], 'Pertamax');
      expect(logs.first['total_price'], 50000);

      final updatedVehicle = await DatabaseHelper.instance.getActiveVehicle();
      expect(updatedVehicle!['odometer_km'], 12600.0);
    });

    test('insertTrip menyimpan perjalanan baru dan bisa diambil kembali', () async {
      final vehicle = await DatabaseHelper.instance.getActiveVehicle();
      final vehicleId = vehicle!['id'] as int;

      final tripId = await DatabaseHelper.instance.insertTrip(
        vehicleId: vehicleId,
        title: 'Rumah → Kampus',
        distanceKm: 12.5,
        durationSec: 1500,
        avgSpeed: 30.0,
        topSpeed: 65.0,
        estimatedFuelL: 0.3,
        startedAt: DateTime.now().toIso8601String(),
      );
      expect(tripId, greaterThan(0));

      final trips = await DatabaseHelper.instance.getTrips(vehicleId);
      expect(trips, isNotEmpty);
      expect(trips.first['title'], 'Rumah → Kampus');
      expect(trips.first['distance_km'], 12.5);
    });
  });
}