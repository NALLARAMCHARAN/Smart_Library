import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/core.dart';
import 'student_detail_screen.dart';
import 'student_form_screen.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});
  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Students')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => go(context, const StudentFormScreen()),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Register'),
      ),
      body: Column(children: [
        SearchBox(hint: 'Search name, register no. or department', onChanged: (v) => setState(() => _q = v)),
        Expanded(
          child: DataBuilder<List<Student>>(
            depsKey: _q,
            load: () => StudentRepository().list(q: _q),
            builder: (context, list) {
              if (list.isEmpty) {
                return const EmptyState(icon: Icons.people_outline, title: 'No students found', subtitle: 'Register a student to get started.');
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final s = list[i];
                  return AppCard(
                    onTap: () => go(context, StudentDetailScreen(studentId: s.id!)),
                    child: Row(children: [
                      CircleAvatar(
                        backgroundColor: AppColors.softBlue,
                        child: Text(s.name.isEmpty ? '?' : s.name[0].toUpperCase(),
                            style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          Text('${s.registerNumber} • ${s.department}', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13)),
                        ]),
                      ),
                      Text('Yr ${s.year}', style: const TextStyle(color: AppColors.teal, fontWeight: FontWeight.w600)),
                    ]),
                  );
                },
              );
            },
          ),
        ),
      ]),
    );
  }
}
