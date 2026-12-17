class Attendance {
  final int id;
  final int employeeId;
  final String employeeName; // hasil JOIN dengan tabel employees
  final String date; // yyyy-MM-dd
  final DateTime checkIn;
  final DateTime? checkOut;

  const Attendance({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.date,
    required this.checkIn,
    this.checkOut,
  });

  /// Durasi kerja; null jika belum check-out.
  Duration? get duration => checkOut?.difference(checkIn);

  factory Attendance.fromMap(Map<String, Object?> m) => Attendance(
        id: m['id'] as int,
        employeeId: m['employee_id'] as int,
        employeeName: (m['name'] as String?) ?? '-',
        date: m['date'] as String,
        checkIn: DateTime.parse(m['check_in'] as String),
        checkOut: m['check_out'] == null
            ? null
            : DateTime.parse(m['check_out'] as String),
      );
}