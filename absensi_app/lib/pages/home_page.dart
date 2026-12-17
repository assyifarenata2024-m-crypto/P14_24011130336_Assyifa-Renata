import 'package:flutter/material.dart';
import '../services/attendance_service.dart';
import '../widgets/scan_result_dialog.dart';
import 'employee_list_page.dart';
import 'history_page.dart';
import 'scanner_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  final _service = AttendanceService();

  Future<void> _scan() async {
    final raw = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScannerPage()),
    );
    if (raw == null || !mounted) return;
    final result = await _service.process(raw);
    if (!mounted) return;
    await showScanResult(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      Center(
        child: FilledButton.icon(
          style: FilledButton.styleFrom(padding: const EdgeInsets.all(28)),
          onPressed: _scan,
          icon: const Icon(Icons.qr_code_scanner, size: 36),
          label: const Text('Scan QR', style: TextStyle(fontSize: 22)),
        ),
      ),
      const EmployeeListPage(),
      const HistoryPage(),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Absensi Karyawan')),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.qr_code_scanner), label: 'Scan'),
          NavigationDestination(
              icon: Icon(Icons.badge), label: 'Karyawan'),
          NavigationDestination(
              icon: Icon(Icons.history), label: 'Riwayat'),
        ],
      ),
    );
  }
}