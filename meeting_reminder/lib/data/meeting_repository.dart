import 'package:hive/hive.dart';
import '../models/meeting.dart';

class MeetingRepository {
  static const boxName = 'meetings';
  Box get box => Hive.box(boxName);

  /// Menyimpan meeting baru dan mengembalikan ID-nya.
  Future<int> add(Meeting m) => box.add(m.toMap());
  Future<void> update(Meeting m) => box.put(m.id, m.toMap());
  Future<void> delete(int id) => box.delete(id);

  Meeting? byId(int id) {
    final m = box.get(id);
    return m == null ? null : Meeting.fromMap(id, m as Map);
  }

  /// Belum selesai di atas, lalu urut berdasarkan waktu.
  List<Meeting> all() {
    final list = box.toMap().entries
        .map((e) => Meeting.fromMap(e.key as int, e.value as Map))
        .toList();
    list.sort((a, b) {
      if (a.done != b.done) return a.done ? 1 : -1;
      return a.dateTime.compareTo(b.dateTime);
    });
    return list;
  }
}