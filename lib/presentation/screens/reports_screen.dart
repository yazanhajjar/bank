import 'package:flutter/material.dart';
import 'package:syrian_bank/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import '../../data/datasources/local_data_source.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _ds = LocalDataSource();
  List<Map<String, Object?>> _r1 = [];
  List<Map<String, Object?>> _r2 = [];
  List<Map<String, Object?>> _r3 = [];
  List<Map<String, Object?>> _r4 = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    _r1 = await _ds.highValueCustomersReport();
    _r2 = await _ds.monthlyBranchTotals(DateTime.now().toIso8601String().substring(0, 7));
    _r3 = await _ds.dailyBranchSummary();
    _r4 = await _ds.cityBranchGrandTotals();
    if (mounted) setState(() {});
  }

  Widget _section(String title, List<Map<String, Object?>> rows) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ExpansionTile(
        leading: const Icon(Icons.analytics_outlined, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        children: rows.map((e) => ListTile(title: Text(e.values.join(' | ')))).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reports)),
      body: ListView(children: [
        _section('FR-34', _r1),
        _section('FR-35', _r2),
        _section('FR-36', _r3),
        _section('FR-37', _r4),
      ]),
    );
  }
}
