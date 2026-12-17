class Trip {
  final String destination;
  final DateTime start;
  final DateTime end;
  final double distanceMeters;
  final String startAddress;
  final String endAddress;

  const Trip({
    required this.destination,
    required this.start,
    required this.end,
    required this.distanceMeters,
    required this.startAddress,
    required this.endAddress,
  });

  Duration get duration => end.difference(start);

  Map<String, dynamic> toMap() => {
        'destination': destination,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'distance': distanceMeters,
        'startAddress': startAddress,
        'endAddress': endAddress,
      };

  factory Trip.fromMap(Map m) => Trip(
        destination: m['destination'] as String,
        start: DateTime.parse(m['start'] as String),
        end: DateTime.parse(m['end'] as String),
        distanceMeters: (m['distance'] as num).toDouble(),
        startAddress: m['startAddress'] as String,
        endAddress: m['endAddress'] as String,
      );
}