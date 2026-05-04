import 'package:flutter/material.dart';
import 'package:syrian_bank/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import '../../data/datasources/local_data_source.dart';

class BranchesScreen extends StatefulWidget {
  const BranchesScreen({super.key});

  @override
  State<BranchesScreen> createState() => _BranchesScreenState();
}

class _BranchesScreenState extends State<BranchesScreen> {
  final _ds = LocalDataSource();
  final _search = TextEditingController();
  List<Map<String, Object?>> _items = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    _items = await _ds.getBranches(query: _search.text.trim());
    if (mounted) setState(() {});
  }

  Future<void> _saveDialog([Map<String, Object?>? item]) async {
    final l10n = AppLocalizations.of(context)!;
    final name = TextEditingController(text: item?['name']?.toString() ?? '');
    final city = TextEditingController(text: item?['city']?.toString() ?? '');
    final address = TextEditingController(text: item?['address']?.toString() ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item == null ? l10n.addBranch : l10n.editBranch),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: InputDecoration(labelText: l10n.name)),
          const SizedBox(height: 8),
          TextField(controller: city, decoration: InputDecoration(labelText: l10n.city)),
          const SizedBox(height: 8),
          TextField(controller: address, decoration: InputDecoration(labelText: l10n.address)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.save)),
        ],
      ),
    );
    if (ok != true) return;

    final success = await _ds.saveBranch(id: item?['id'] as int?, name: name.text.trim(), city: city.text.trim(), address: address.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? l10n.saved : l10n.failedAction)));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.branches)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(controller: _search, decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.searchByNameOrCity), onChanged: (_) => _load()),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            itemCount: _items.length,
            itemBuilder: (_, i) {
              final b = _items[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: AppColors.primary.withValues(alpha: 0.12), child: const Icon(Icons.account_tree_outlined, color: AppColors.primary)),
                  title: Text(b['name'].toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${b['city']} - ${b['address']}'),
                  trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () => _saveDialog(b)),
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
