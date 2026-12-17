import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/attendance.dart';
import '../models/employee.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();
  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'absensi.db');
    return openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute('''
        CREATE TABLE employees (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          department TEXT NOT NULL,
          employee_code TEXT NOT NULL UNIQUE,
          photo_path TEXT)''');

      await db.execute('''
        CREATE TABLE attendance(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          employee_id INTEGER NOT NULL,
          date TEXT NOT NULL,
          check_in TEXT NOT NULL,
          check_out TEXT,
          FOREIGN KEY(employee_id) REFERENCES employees (id),
          UNIQUE (employee_id, date))''');

      const seed = [
        ['Andi Pratama', 'IT', 'EMP-001'],
        ['Budi Santoso', 'Keuangan', 'EMP-002'],
        ['Citra Lestari', 'HRD', 'EMP-003'],
        ['Dewi Anggraini', 'Pemasaran', 'EMP-004'],
      ];

      for (final s in seed) {
        await db.insert('employees', {
          'name': s[0],
          'department': s[1],
          'employee_code': s[2],
        });
      }
    });
  }

  Future<List<Employee>> employees() async {
    final rows =
        await (await db).query('employees', orderBy: 'employee_code');
    return rows.map(Employee.fromMap).toList();
  }

  Future<Employee?> employeeById(int id) async {
    final rows =
        await (await db).query('employees', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Employee.fromMap(rows.first);
  }

  /// Baris absensi seorang karyawan pada tanggal tertentu (atau null).
  Future<Attendance?> attendanceOf(int employeeId, String date) async {
    final rows = await (await db).query('attendance',
        where: 'employee_id = ? AND date = ?', whereArgs: [employeeId, date]);
    return rows.isEmpty ? null : Attendance.fromMap(rows.first);
  }

  Future<void> insertCheckIn(int employeeId, String date, DateTime t) async {
    await (await db).insert('attendance', {
      'employee_id': employeeId,
      'date': date,
      'check_in': t.toIso8601String(),
    });
  }

  Future<void> updateCheckOut(int attendanceId, DateTime t) async {
    await (await db).update(
      'attendance',
      {'check_out': t.toIso8601String()},
      where: 'id = ?',
      whereArgs: [attendanceId],
    );
  }

  Future<List<Attendance>> attendanceByDate(String date) async {
    final rows = await (await db).rawQuery('''
      SELECT a.*, e.name FROM attendance a
      JOIN employees e ON e.id = a.employee_id
      WHERE a.date = ?
      ORDER BY a.check_in''', [date]);
    return rows.map(Attendance.fromMap).toList();
  }
}