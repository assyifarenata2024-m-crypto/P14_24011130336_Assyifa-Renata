class Employee {
  final int id;
  final String name;
  final String department;
  final String code; // contoh: EMP-001
  final String? photoPath; // opsional untuk tantangan bonus

  const Employee({
    required this.id,
    required this.name,
    required this.department,
    required this.code,
    this.photoPath,
  });

  factory Employee.fromMap(Map<String, Object?> m) => Employee(
        id: m['id'] as int,
        name: m['name'] as String,
        department: m['department'] as String,
        code: m['employee_code'] as String,
        photoPath: m['photo_path'] as String?,
      );
}