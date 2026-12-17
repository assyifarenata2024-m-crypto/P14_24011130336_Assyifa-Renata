import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../models/employee.dart';

class EmployeeQrPage extends StatefulWidget {
  final Employee employee;
  const EmployeeQrPage({super.key, required this.employee});

  @override
  State<EmployeeQrPage> createState() => _EmployeeQrPageState();
}

class _EmployeeQrPageState extends State<EmployeeQrPage> {
  late final String _payload;

  @override
  void initState() {
    super.initState();
    _payload = jsonEncode({
      'employee_id': widget.employee.id,
      'code': widget.employee.code,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _share() async {
    final painter = QrPainter(
      data: _payload,
      version: QrVersions.auto,
      errorCorrectionLevel: QrErrorCorrectLevel.M,
      emptyColor: Colors.white,
      gapless: true,
    );
    final bytes = await painter.toImageData(600);
    if (bytes == null) return;

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/qr_${widget.employee.code}.png');
    await file.writeAsBytes(bytes.buffer.asUint8List());

    await SharePlus.instance.share(ShareParams(
      text: 'Kartu absensi ${widget.employee.name}',
      files: [XFile(file.path, mimeType: 'image/png')],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.employee;
    return Scaffold(
      appBar: AppBar(title: const Text('Kartu QR Absensi')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(e.name, style: Theme.of(context).textTheme.headlineSmall),
            Text('${e.code} • ${e.department}'),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white, // quiet zone putih di sekitar QR
              child: QrImageView(
                data: _payload,
                version: QrVersions.auto,
                size: 240,
                errorCorrectionLevel: QrErrorCorrectLevel.M,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _share,
              icon: const Icon(Icons.share),
              label: const Text('Bagikan Kartu QR'),
            ),
          ],
        ),
      ),
    );
  }
}