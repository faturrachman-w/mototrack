import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/database/database_helper.dart';

class AddFuelSheet extends StatefulWidget {
  const AddFuelSheet({super.key});

  @override
  State<AddFuelSheet> createState() => _AddFuelSheetState();
}

class _AddFuelSheetState extends State<AddFuelSheet> {
  int _selectedFuel = 1; // 0: Pertalite, 1: Pertamax, 2: Pertamax Turbo
  final _fuels = const ['Pertalite', 'Pertamax', 'Pertamax Turbo'];

  final _priceCtrl = TextEditingController(text: '50.000');
  final _literCtrl = TextEditingController(text: '3.88');
  final _odoCtrl = TextEditingController(text: '12.450');
  bool _isFullTank = true;

  @override
  void dispose() {
    _priceCtrl.dispose();
    _literCtrl.dispose();
    _odoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),

            // Header + Close Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Catat Isi Bensin',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.two_wheeler,
                            size: 14,
                            color: AppTheme.primary,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Honda Vario 160',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.inputBg,
                    side: const BorderSide(color: AppTheme.border),
                  ),
                  icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Jenis BBM Chips
            const Text(
              'Jenis BBM',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: List.generate(_fuels.length, (index) {
                final selected = _selectedFuel == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedFuel = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primary : AppTheme.inputBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selected ? AppTheme.primary : AppTheme.border,
                        ),
                      ),
                      child: Text(
                        _fuels[index],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: selected ? AppTheme.bg : Colors.white70,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 18),

            // Total Harga
            const Text(
              'Total Harga (Rp)',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
              decoration: InputDecoration(
                prefixText: 'Rp ',
                prefixStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
                filled: true,
                fillColor: AppTheme.inputBg,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppTheme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: AppTheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Jumlah Liter & Odometer
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jumlah Liter',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _SmallInputBox(controller: _literCtrl, suffix: 'L'),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Odometer Saat Ini',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _SmallInputBox(controller: _odoCtrl, suffix: 'km'),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Switch Full Tank
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.inputBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Isi Penuh (Full Tank)',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Untuk kalibrasi km/L akurat',
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _isFullTank,
                    activeThumbColor: AppTheme.bg,
                    activeTrackColor: AppTheme.primary,
                    onChanged: (v) => setState(() => _isFullTank = v),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Tombol Simpan
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: () async {
                  final vehicle =
                      await DatabaseHelper.instance.getActiveVehicle();
                  if (vehicle == null) return;

                  final cleanPrice =
                      int.tryParse(_priceCtrl.text.replaceAll('.', '')) ?? 0;
                  final liters = double.tryParse(_literCtrl.text) ?? 0;
                  final odo =
                      double.tryParse(_odoCtrl.text.replaceAll('.', '')) ?? 0;

                  await DatabaseHelper.instance.insertFuelLog(
                    vehicleId: vehicle['id'] as int,
                    fuelType: _fuels[_selectedFuel],
                    totalPrice: cleanPrice,
                    liters: liters,
                    odometerKm: odo,
                    isFullTank: _isFullTank,
                  );

                  if (!context.mounted) return;
                  Navigator.pop(context, true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Catatan bensin tersimpan ke SQLite!'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.bg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: const Text(
                  'Simpan Catatan',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallInputBox extends StatelessWidget {
  final TextEditingController controller;
  final String suffix;

  const _SmallInputBox({required this.controller, required this.suffix});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
      decoration: InputDecoration(
        suffixText: suffix,
        suffixStyle: const TextStyle(
          color: AppTheme.textMuted,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        filled: true,
        fillColor: AppTheme.inputBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
        ),
      ),
    );
  }
}