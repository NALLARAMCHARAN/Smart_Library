import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/core.dart';

class StudentFormScreen extends StatefulWidget {
  final Student? student;
  const StudentFormScreen({super.key, this.student});
  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _form = GlobalKey<FormState>();
  final _reg = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _section = TextEditingController();
  final _address = TextEditingController();
  String _dept = AppConst.departments.first;
  int _year = 1;
  String _gender = '';
  bool _busy = false;

  bool get _editing => widget.student != null;

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    if (s != null) {
      _reg.text = s.registerNumber;
      _name.text = s.name;
      _email.text = s.email;
      _phone.text = s.phone;
      _section.text = s.section;
      _address.text = s.address;
      _dept = AppConst.departments.contains(s.department) ? s.department : 'Other';
      _year = s.year.clamp(1, 6);
      _gender = s.gender;
    }
  }

  @override
  void dispose() {
    for (final c in [_reg, _name, _email, _phone, _section, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final s = Student(
        id: widget.student?.id,
        registerNumber: _reg.text.trim().toUpperCase(),
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        department: _dept,
        year: _year,
        section: _section.text.trim(),
        gender: _gender,
        address: _address.text.trim(),
        createdAt: widget.student?.createdAt ?? '',
      );
      if (_editing) {
        await StudentRepository().update(s);
      } else {
        await StudentRepository().add(s);
      }
      if (!mounted) return;
      context.read<AppState>().dataChanged();
      showMsg(context, _editing
          ? 'Student updated'
          : 'Student registered. Login: ${s.registerNumber.toLowerCase()} / ${AppConst.defaultStudentPassword}');
      Navigator.pop(context);
    } on AppException catch (e) {
      if (mounted) showMsg(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _f(TextEditingController c, String label,
          {String? Function(String?)? v, TextInputType? type, int lines = 1, bool caps = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: c,
          keyboardType: type,
          maxLines: lines,
          textCapitalization: caps ? TextCapitalization.characters : TextCapitalization.none,
          decoration: inputDec(label),
          validator: v,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit Student' : 'Register Student')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          _f(_reg, 'Register number', v: (v) => Validators.required(v, 'Register number'), caps: true),
          _f(_name, 'Full name', v: (v) => Validators.required(v, 'Full name')),
          _f(_email, 'Email', v: Validators.email, type: TextInputType.emailAddress),
          _f(_phone, 'Phone number', v: Validators.phone, type: TextInputType.phone),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: DropdownButtonFormField<String>(
              value: _dept,
              isExpanded: true,
              decoration: inputDec('Department'),
              items: [for (final d in AppConst.departments) DropdownMenuItem(value: d, child: Text(d))],
              onChanged: (v) => setState(() => _dept = v ?? _dept),
            ),
          ),
          Row(children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: DropdownButtonFormField<int>(
                  value: _year,
                  decoration: inputDec('Year'),
                  items: [for (var y = 1; y <= 6; y++) DropdownMenuItem(value: y, child: Text('Year $y'))],
                  onChanged: (v) => setState(() => _year = v ?? _year),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _f(_section, 'Section', caps: true)),
          ]),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: DropdownButtonFormField<String>(
              value: _gender,
              decoration: inputDec('Gender (optional)'),
              items: const [
                DropdownMenuItem(value: '', child: Text('Prefer not to say')),
                DropdownMenuItem(value: 'Male', child: Text('Male')),
                DropdownMenuItem(value: 'Female', child: Text('Female')),
                DropdownMenuItem(value: 'Other', child: Text('Other')),
              ],
              onChanged: (v) => setState(() => _gender = v ?? ''),
            ),
          ),
          _f(_address, 'Address (optional)', lines: 2),
          if (!_editing)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                'A student login is created automatically: username = register number, password = ${AppConst.defaultStudentPassword}.',
                style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
              ),
            ),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(_editing ? 'Save changes' : 'Register student'),
            ),
          ),
        ]),
      ),
    );
  }
}
