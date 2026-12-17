import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/trip_repository.dart';
import '../services/location_service.dart';

class TripHistoryPage extends StatelessWidget {
  const TripHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final trips = TripRepository().all();
    final fmt = DateFormat('dd/MM/yyyy HH:mm');
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Perjalanan')),
      body: trips.isEmpty
          ? const Center(child: Text('Belum ada perjalanan'))
          : ListView.separated(
              itemCount: trips.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final t = trips[i];
                return ListTile(
                  leading: const Icon(Icons.route),
                  title: Text(t.destination),
                  subtitle: Text('${fmt.format(t.start)}\n'
                      '${t.startAddress} → ${t.endAddress}'),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(LocationService.formatDistance(
                          t.distanceMeters)),
                      Text('${t.duration.inMinutes} menit'),
                    ],
                  ),
                );
              },
            ),
    );
  }
}