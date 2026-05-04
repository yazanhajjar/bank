import 'package:flutter/material.dart';
import 'package:syrian_bank/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import '../../data/datasources/local_data_source.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _ds = LocalDataSource();
  final _search = TextEditingController();
  List<Map<String, Object?>> _items = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    _items = await _ds.getCustomers(query: _search.text.trim());
    if (mounted) setState(() {});
  }

  Future<void> _saveDialog([Map<String, Object?>? item]) async {
    final l10n = AppLocalizations.of(context)!;
    final fullName = TextEditingController(text: item?['full_name']?.toString() ?? '');
    final nationalId = TextEditingController(text: item?['national_id']?.toString() ?? '');
    final phone = TextEditingController(text: item?['phone']?.toString() ?? '');
    final address = TextEditingController(text: item?['address']?.toString() ?? '');

    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: Text(item == null ? l10n.addCustomer : l10n.editCustomer),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: fullName, decoration: InputDecoration(labelText: l10n.name)),
        const SizedBox(height: 8),
        TextField(controller: nationalId, decoration: InputDecoration(labelText: l10n.nationalId)),
        const SizedBox(height: 8),
        TextField(controller: phone, decoration: InputDecoration(labelText: l10n.phone)),
        const SizedBox(height: 8),
        TextField(controller: address, decoration: InputDecoration(labelText: l10n.address)),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)), FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.save))],
    ));

    if (ok != true) return;
    final success = await _ds.saveCustomer(id: item?['id'] as int?, fullName: fullName.text.trim(), nationalId: nationalId.text.trim(), phone: phone.text.trim(), address: address.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? l10n.saved : l10n.failedAction)));
    _load();
  }

  Future<void> _delete(int id) async {
    final l10n = AppLocalizations.of(context)!;
    final success = await _ds.deleteCustomer(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? l10n.deleted : l10n.cannotDeleteRelated)));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.customers)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(controller: _search, decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.searchByNameOrNationalId), onChanged: (_) => _load()),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            itemCount: _items.length,
            itemBuilder: (_, i) {
              final c = _items[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: AppColors.primary.withValues(alpha: 0.12), child: const Icon(Icons.badge_outlined, color: AppColors.primary)),
                  title: Text(c['full_name'].toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${c['national_id']} - ${c['phone']}'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(icon: const Icon(Icons.edit), onPressed: () => _saveDialog(c)),
                    IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _delete(c['id'] as int)),
                  ]),
                ),
              );
            },
          ),
        )
      ]),
      floatingActionButton: FloatingActionButton(onPressed: () => _saveDialog(), child: const Icon(Icons.add)),
    );
  }
}
