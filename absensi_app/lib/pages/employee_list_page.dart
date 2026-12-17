import 'package:flutter/material.dart';
import '../data/db_helper.dart';
import '../models/employee.dart';
import 'employee_qr_page.dart';

class EmployeeListPage extends StatelessWidget {
  const EmployeeListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Employee>>(
      future: DbHelper.instance.employees(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snap.data!;
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final e = list[i];
            return ListTile(
              leading: CircleAvatar(child: Text(e.name[0])),
              title: Text(e.name),
              subtitle: Text('${e.code} • ${e.department}'),
              trailing: const Icon(Icons.qr_code_2),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => EmployeeQrPage(employee: e)),
              ),
            );
          },
        );
      },
    );
  }
}