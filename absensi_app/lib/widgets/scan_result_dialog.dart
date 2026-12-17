import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../services/attendance_service.dart';

Future<void> showScanResult(BuildContext context, ScanResult r) {
  final ok = r.status != ScanStatus.rejected;
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ok)
            Lottie.asset(
              'assets/lottie/success.json',
              width: 160,
              repeat: false,
              errorBuilder: (_, _, _) => const Icon(
                  Icons.check_circle, color: Colors.green, size: 120),
            )
          else
            const Icon(Icons.cancel, color: Colors.red, size: 120),
          const SizedBox(height: 12),
          Text(
            switch (r.status) {
              ScanStatus.checkIn => 'CHECK-IN BERHASIL',
              ScanStatus.checkOut => 'CHECK-OUT BERHASIL',
              ScanStatus.rejected => 'DITOLAK',
            },
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(r.message, textAlign: TextAlign.center),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}