import 'package:sqflite/sqflite.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/helpers.dart';
import '../database/database_helper.dart';
import '../models/models.dart';

class StudentRepository {
  Future<Database> get _db => DatabaseHelper.instance.db;

  Future<List<Student>> list({String q = ''}) async {
    final db = await _db;
    final like = '%${q.trim()}%';
    final rows = q.trim().isEmpty
        ? await db.query('students', orderBy: 'name COLLATE NOCASE')
        : await db.query('students',
            where: 'name LIKE ? OR register_number LIKE ? OR department LIKE ? OR email LIKE ?',
            whereArgs: [like, like, like, like],
            orderBy: 'name COLLATE NOCASE');
    return rows.map(Student.fromMap).toList();
  }

  Future<Student?> get(int id) async {
    final db = await _db;
    final r = await db.query('students', where: 'id = ?', whereArgs: [id], limit: 1);
    return r.isEmpty ? null : Student.fromMap(r.first);
  }

  /// Registers a student and creates a login (username = register number,
  /// default password = Student@123).
  Future<int> add(Student s) async {
    final db = await _db;
    return db.transaction((txn) async {
      final dup = await txn.query('students',
          where: 'UPPER(register_number) = ?', whereArgs: [s.registerNumber.toUpperCase()]);
      if (dup.isNotEmpty) throw AppException('Register number ${s.registerNumber} already exists');
      final id = await txn.insert('students', s.toMap());
      final uname = s.registerNumber.toLowerCase();
      final exists = await txn.query('users', where: 'LOWER(username) = ?', whereArgs: [uname]);
      if (exists.isEmpty) {
        await txn.insert('users', {
          'username': uname,
          'password_hash': hashPassword(AppConst.defaultStudentPassword),
          'full_name': s.name,
          'role': AppConst.roleStudent,
          'student_id': id,
          'is_active': 1,
          'created_at': sqlDateTime(DateTime.now()),
        });
      }
      return id;
    });
  }

  Future<void> update(Student s) async {
    final db = await _db;
    await db.transaction((txn) async {
      final dup = await txn.query('students',
          where: 'UPPER(register_number) = ? AND id != ?',
          whereArgs: [s.registerNumber.toUpperCase(), s.id]);
      if (dup.isNotEmpty) throw AppException('Register number ${s.registerNumber} already exists');
      final old = await txn.query('students', where: 'id = ?', whereArgs: [s.id]);
      final map = s.toMap();
      if (old.isNotEmpty) map['created_at'] = old.first['created_at'];
      await txn.update('students', map, where: 'id = ?', whereArgs: [s.id]);
      await txn.update('users', {'full_name': s.name}, where: 'student_id = ?', whereArgs: [s.id]);
    });
  }

  Future<void> delete(int id) async {
    final db = await _db;
    final r = await db.rawQuery(
        "SELECT COUNT(*) c FROM loans WHERE student_id = ? AND status = 'ISSUED'", [id]);
    if ((r.first['c'] as num) > 0) {
      throw AppException('This student still has borrowed books. Return them before deleting.');
    }
    await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }
}
