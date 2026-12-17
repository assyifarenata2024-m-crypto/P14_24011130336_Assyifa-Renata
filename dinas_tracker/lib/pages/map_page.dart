import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../data/trip_repository.dart';
import '../models/trip.dart';
import '../services/location_service.dart';
import 'trip_history_page.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  static const _kantor = LatLng(-6.2458, 107.0084);
  final _mapCtrl = MapController();
  StreamSubscription<Position>? _sub;
  final List<LatLng> _jejak = [];
  LatLng? _posisiSaatIni;
  bool _tracking = false;
  DateTime? _mulai;
  String _tujuan = '';
  String _alamatAwal = '';
  String _alamat = '';
  double _jarak = 0;
  double _kecepatan = 0;
  double _jarakSejakAlamat = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _keLokasiSaya());
  }

  @override
  void dispose() {
    _sub?.cancel();
    _mapCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _keLokasiSaya() async {
    final err = await LocationService.ensurePermission();
    if (!mounted) return;
    if (err != null) return _snack(err);
    final p = await LocationService.current();
    final pos = LatLng(p.latitude, p.longitude);
    setState(() => _posisiSaatIni = pos);
    _mapCtrl.move(pos, 16);
  }

  Future<String?> _tanyaTujuan() {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tujuan perjalanan dinas'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
              hintText: 'contoh: Kantor Cabang Bekasi'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Mulai'),
          ),
        ],
      ),
    );
  }

  Future<void> _mulaiPerjalanan() async {
    final tujuan = await _tanyaTujuan();
    if (tujuan == null || tujuan.isEmpty) return;

    final err = await LocationService.ensurePermission();
    if (!mounted) return;
    if (err != null) return _snack(err);

    final p = await LocationService.current();
    final awal = LatLng(p.latitude, p.longitude);
    final alamat = await LocationService.address(p.latitude, p.longitude);
    if (!mounted) return;

    setState(() {
      _tracking = true;
      _tujuan = tujuan;
      _mulai = DateTime.now();
      _posisiSaatIni = awal;
      _jejak
        ..clear()
        ..add(awal);
      _jarak = 0;
      _jarakSejakAlamat = 0;
      _kecepatan = 0;
      _alamat = alamat;
      _alamatAwal = alamat;
    });

    _mapCtrl.move(awal, 17);
    _sub = LocationService.stream().listen(_onPosisi);
  }

  void _onPosisi(Position p) {
    final baru = LatLng(p.latitude, p.longitude);
    final lama = _jejak.last;
    final d = Geolocator.distanceBetween(
        lama.latitude, lama.longitude, baru.latitude, baru.longitude);

    setState(() {
      _posisiSaatIni = baru;
      _jejak.add(baru);
      _jarak += d;
      _jarakSejakAlamat += d;
      _kecepatan = p.speed < 0 ? 0 : p.speed * 3.6;
    });

    _mapCtrl.move(baru, _mapCtrl.camera.zoom);

    if (_jarakSejakAlamat >= 500) {
      _jarakSejakAlamat = 0;
      LocationService.address(p.latitude, p.longitude).then((a) {
        if (mounted) setState(() => _alamat = a);
      });
    }
  }

  Future<void> _selesai() async {
    await _sub?.cancel();
    _sub = null;

    final akhir = _jejak.last;
    final alamatAkhir =
        await LocationService.address(akhir.latitude, akhir.longitude);

    final trip = Trip(
      destination: _tujuan,
      start: _mulai!,
      end: DateTime.now(),
      distanceMeters: _jarak,
      startAddress: _alamatAwal,
      endAddress: alamatAkhir,
    );

    await TripRepository().add(trip);
    if (!mounted) return;
    setState(() => _tracking = false);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Perjalanan selesai'),
        content: Text(
          'Tujuan: ${trip.destination}\n'
          'Jarak: ${LocationService.formatDistance(trip.distanceMeters)}\n'
          'Durasi: ${trip.duration.inMinutes} menit\n'
          'Dari: ${trip.startAddress}\n'
          'Sampai: ${trip.endAddress}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tracking Perjalanan Dinas'),
        actions: [
          IconButton(
            tooltip: 'Riwayat',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TripHistoryPage()),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapCtrl,
            options: const MapOptions(initialCenter: _kantor, initialZoom: 13),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.dinas_tracker',
              ),
              PolylineLayer(polylines: [
                if (_jejak.length > 1)
                  Polyline(
                      points: List.of(_jejak),
                      strokeWidth: 5,
                      color: Colors.indigo),
              ]),
              MarkerLayer(markers: [
                const Marker(
                    point: _kantor,
                    width: 40,
                    height: 40,
                    child: Icon(Icons.business, color: Colors.red, size: 36)),
                if (_jejak.isNotEmpty)
                  Marker(
                      point: _jejak.first,
                      width: 36,
                      height: 36,
                      child: const Icon(Icons.location_on,
                          color: Colors.green, size: 36)),
                if (_posisiSaatIni != null)
                  Marker(
                      point: _posisiSaatIni!,
                      width: 30,
                      height: 30,
                      child:
                          const Icon(Icons.navigation, color: Colors.blue)),
              ]),
              const SimpleAttributionWidget(
                  source: Text('OpenStreetMap contributors')),
            ],
          ),
          Positioned(
            top: 12,
            right: 12,
            child: FloatingActionButton.small(
              heroTag: 'lokasi',
              onPressed: _keLokasiSaya,
              child: const Icon(Icons.my_location),
            ),
          ),
          Positioned(left: 12, right: 12, bottom: 16, child: _panel()),
        ],
      ),
    );
  }

  Widget _panel() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _tracking
                  ? 'Status: Dalam perjalanan ke $_tujuan'
                  : 'Status: Tidak ada perjalanan aktif',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (_tracking) ...[
              const SizedBox(height: 8),
              Text('Kecepatan: ${_kecepatan.toStringAsFixed(1)} km/jam'),
              Text('Jarak: ${LocationService.formatDistance(_jarak)}'),
              Text('Alamat: $_alamat',
                  maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: _tracking
                  ? FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.red),
                      onPressed: _selesai,
                      icon: const Icon(Icons.stop),
                      label: const Text('Selesai Perjalanan'),
                    )
                  : FilledButton.icon(
                      onPressed: _mulaiPerjalanan,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Mulai Perjalanan'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}