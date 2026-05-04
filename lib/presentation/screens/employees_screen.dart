import 'package:flutter/material.dart';
import 'package:syrian_bank/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/employee.dart';
import '../../data/datasources/local_data_source.dart';

class EmployeesScreen extends StatefulWidget {
  final Employee employee;
  const EmployeesScreen({super.key, required this.employee});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final _ds = LocalDataSource();
  List<Map<String, Object?>> _items = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    _items = await _ds.getEmployees(widget.employee.branchId);
    if (mounted) setState(() {});
  }

  Future<void> _saveDialog([Map<String, Object?>? item]) async {
    final l10n = AppLocalizations.of(context)!;
    final name = TextEditingController(text: item?['name']?.toString() ?? '');
    final phone = TextEditingController(text: item?['phone']?.toString() ?? '');
    final role = TextEditingController(text: item?['role']?.toString() ?? l10n.role);
    final username = TextEditingController(text: item?['username']?.toString() ?? '');
    final password = TextEditingController(text: item?['password']?.toString() ?? '123456');

    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: Text(item == null ? l10n.addEmployee : l10n.editEmployee),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: l10n.name)),
        const SizedBox(height: 8),
        TextField(controller: phone, decoration: InputDecoration(labelText: l10n.phone)),
        const SizedBox(height: 8),
        TextField(controller: role, decoration: InputDecoration(labelText: l10n.role)),
        const SizedBox(height: 8),
        TextField(controller: username, decoration: InputDecoration(labelText: l10n.username)),
        const SizedBox(height: 8),
        TextField(controller: password, decoration: InputDecoration(labelText: l10n.password)),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)), FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.save))],
    ));

    if (ok != true) return;
    final success = await _ds.saveEmployee(id: item?['id'] as int?, branchId: widget.employee.branchId, name: name.text.trim(), phone: phone.text.trim(), role: role.text.trim(), username: username.text.trim(), password: password.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? l10n.saved : l10n.failedAction)));
    _load();
  }

  Future<void> _delete(int id) async {
    final l10n = AppLocalizations.of(context)!;
    final success = await _ds.deleteEmployee(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? l10n.deleted : l10n.cannotDeleteRelated)));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.employees)),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _items.length,
        itemBuilder: (_, i) {
          final e = _items[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(backgroundColor: AppColors.primary.withValues(alpha: 0.12), child: const Icon(Icons.person_outline, color: AppColors.primary)),
              title: Text(e['name'].toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${e['phone']} - ${e['role']}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(icon: const Icon(Icons.edit), onPressed: () => _saveDialog(e)),
                IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _delete(e['id'] as int)),
              ]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _saveDialog(), child: const Icon(Icons.add)),
    );
  }
}
