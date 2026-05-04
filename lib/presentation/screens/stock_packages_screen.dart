import 'package:flutter/material.dart';
import 'package:syrian_bank/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/employee.dart';
import '../../data/datasources/local_data_source.dart';

class StockPackagesScreen extends StatefulWidget {
  final Employee employee;
  const StockPackagesScreen({super.key, required this.employee});

  @override
  State<StockPackagesScreen> createState() => _StockPackagesScreenState();
}

class _StockPackagesScreenState extends State<StockPackagesScreen> {
  final _ds = LocalDataSource();
  double _stock = 0;
  List<Map<String, Object?>> _packages = [];
  String _status = '';

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    _stock = await _ds.getBranchStock(widget.employee.branchId);
    _packages = await _ds.getPackages(status: _status.isEmpty ? null : _status);
    if (mounted) setState(() {});
  }

  Future<void> _addShipment() async {
    final l10n = AppLocalizations.of(context)!;
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.addShipment),
        content: TextField(controller: c, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l10n.quantity)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.add)),
        ],
      ),
    );
    if (ok != true) return;
    await _ds.addStockShipment(widget.employee.branchId, double.tryParse(c.text) ?? 0);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final statuses = {
      '': l10n.all,
      l10n.statusReceived: l10n.statusReceived,
      l10n.statusCounted: l10n.statusCounted,
      l10n.statusPacked: l10n.statusPacked,
      l10n.statusSent: l10n.statusSent,
      l10n.statusDestroyed: l10n.statusDestroyed,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.stockPackages)),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: AppColors.success.withValues(alpha: 0.15), child: const Icon(Icons.savings_outlined, color: AppColors.success)),
              title: Text(l10n.stockCurrent),
              subtitle: Text(_stock.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _status,
                  items: statuses.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v) { _status = v ?? ''; _load(); },
                  decoration: InputDecoration(labelText: l10n.filter),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(onPressed: () { _status = ''; _load(); }, child: Text(l10n.reset)),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _packages.length,
              itemBuilder: (_, i) {
                final p = _packages[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: AppColors.accent.withValues(alpha: 0.15), child: const Icon(Icons.inventory_2_outlined, color: AppColors.accent)),
                    title: Text('${l10n.packages} #${p['id']} - ${p['status']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(p['created_at'].toString()),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(onPressed: _addShipment, child: const Icon(Icons.add)),
    );
  }
}
