import 'package:flutter/material.dart';
import 'package:syrian_bank/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_constants.dart';
import '../../data/datasources/local_data_source.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/entities/employee.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/usecases/add_transaction_usecase.dart';
import '../../domain/usecases/delete_transaction_usecase.dart';
import '../../domain/usecases/get_transactions_usecase.dart';

class TransactionsScreen extends StatefulWidget {
  final Employee employee;
  const TransactionsScreen({super.key, required this.employee});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  late final GetTransactionsUseCase _getTransactionsUseCase;
  late final AddTransactionUseCase _addTransactionUseCase;
  late final DeleteTransactionUseCase _deleteTransactionUseCase;
  final _ds = LocalDataSource();

  final _searchController = TextEditingController();
  final _fromDateController = TextEditingController();
  final _toDateController = TextEditingController();
  final _minController = TextEditingController();
  final _maxController = TextEditingController();
  String _sortBy = 'date_desc';

  List<TransactionEntity> _transactions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final repo = TransactionRepositoryImpl(LocalDataSource());
    _getTransactionsUseCase = GetTransactionsUseCase(repo);
    _addTransactionUseCase = AddTransactionUseCase(repo);
    _deleteTransactionUseCase = DeleteTransactionUseCase(repo);
    _loadTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fromDateController.dispose();
    _toDateController.dispose();
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  Future<void> _loadTransactions() async {
    setState(() => _loading = true);
    var data = await _getTransactionsUseCase(query: _searchController.text.trim());
    final from = _fromDateController.text.trim().isEmpty ? null : DateTime.tryParse(_fromDateController.text.trim());
    final to = _toDateController.text.trim().isEmpty ? null : DateTime.tryParse(_toDateController.text.trim());
    final min = double.tryParse(_minController.text.trim());
    final max = double.tryParse(_maxController.text.trim());

    data = data.where((t) {
      final d = DateTime.tryParse(t.createdAt);
      if (from != null && (d == null || d.isBefore(from))) return false;
      if (to != null && (d == null || d.isAfter(to.add(const Duration(days: 1))))) return false;
      if (min != null && t.oldAmount < min) return false;
      if (max != null && t.oldAmount > max) return false;
      return true;
    }).toList();

    data.sort((a, b) {
      switch (_sortBy) {
        case 'amount_asc':
          return a.oldAmount.compareTo(b.oldAmount);
        case 'amount_desc':
          return b.oldAmount.compareTo(a.oldAmount);
        default:
          return b.createdAt.compareTo(a.createdAt);
      }
    });

    if (!mounted) return;
    setState(() { _transactions = data; _loading = false; });
  }

  Future<void> _pickDate(TextEditingController c) async {
    final d = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (d == null) return;
    c.text = d.toIso8601String().substring(0, 10);
    _loadTransactions();
  }

  Future<void> _onAddTransaction() async {
    final l10n = AppLocalizations.of(context)!;
    final customerController = TextEditingController();
    final amountController = TextEditingController();
    final ok = await _txDialog(l10n.addTransaction, customerController, amountController, customerEnabled: true);
    if (ok != true) return;

    final success = await _addTransactionUseCase(customerName: customerController.text.trim(), oldAmount: double.parse(amountController.text.trim()), employeeId: widget.employee.id, branchId: widget.employee.branchId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? l10n.successSaved : l10n.failedAction)));
    if (success) await _loadTransactions();
  }

  Future<void> _onEditTransaction(TransactionEntity tx) async {
    final l10n = AppLocalizations.of(context)!;
    final customerController = TextEditingController(text: tx.customerName);
    final amountController = TextEditingController(text: tx.oldAmount.toStringAsFixed(0));
    final ok = await _txDialog(l10n.editTransaction, customerController, amountController, customerEnabled: false);
    if (ok != true) return;
    final success = await _ds.updateTransaction(tx.id, double.parse(amountController.text.trim()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? l10n.successSaved : l10n.failedAction)));
    if (success) await _loadTransactions();
  }

  Future<bool?> _txDialog(String title, TextEditingController customerController, TextEditingController amountController, {required bool customerEnabled}) {
    final l10n = AppLocalizations.of(context)!;
    final formKey = GlobalKey<FormState>();
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: customerController, enabled: customerEnabled, decoration: InputDecoration(labelText: l10n.customerName), validator: (v) => (v == null || v.trim().isEmpty) ? l10n.requiredField : null),
            const SizedBox(height: 8),
            TextFormField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.oldAmount),
              validator: (v) {
                final value = double.tryParse(v ?? '');
                if (value == null) return l10n.invalidAmount;
                if (value <= AppConstants.minOldAmount || value >= AppConstants.maxOldAmount) return l10n.invalidAmount;
                return null;
              },
            ),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)), FilledButton(onPressed: () => formKey.currentState!.validate() ? Navigator.pop(context, true) : null, child: Text(l10n.save))],
      ),
    );
  }

  Future<void> _confirmDelete(int id) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.deleteConfirmTitle),
        content: Text(l10n.deleteConfirmMessage),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)), FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.delete))],
      ),
    );
    if (ok != true) return;
    final success = await _deleteTransactionUseCase(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? l10n.successDeleted : l10n.failedAction)));
    if (success) await _loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.transactions)),
      body: Column(children: [
        Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(children: [
              TextField(controller: _searchController, decoration: InputDecoration(hintText: l10n.customerName, prefixIcon: const Icon(Icons.search)), onChanged: (_) => _loadTransactions()),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: _fromDateController, readOnly: true, onTap: () => _pickDate(_fromDateController), decoration: InputDecoration(labelText: l10n.fromDate))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: _toDateController, readOnly: true, onTap: () => _pickDate(_toDateController), decoration: InputDecoration(labelText: l10n.toDate))),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: _minController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Min'), onChanged: (_) => _loadTransactions())),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: _maxController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Max'), onChanged: (_) => _loadTransactions())),
                const SizedBox(width: 8),
                DropdownButton<String>(value: _sortBy, items: const [DropdownMenuItem(value: 'date_desc', child: Text('Date')), DropdownMenuItem(value: 'amount_asc', child: Text('Amount ↑')), DropdownMenuItem(value: 'amount_desc', child: Text('Amount ↓'))], onChanged: (v) { if (v != null) { _sortBy = v; _loadTransactions(); } }),
              ]),
            ]),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _transactions.length,
                  itemBuilder: (_, i) {
                    final tx = _transactions[i];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: AppColors.primary.withValues(alpha: 0.12), child: const Icon(Icons.swap_horiz, color: AppColors.primary)),
                        title: Text(tx.customerName, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${l10n.oldAmount}: ${tx.oldAmount.toStringAsFixed(0)} | ${l10n.newAmount}: ${tx.newAmount.toStringAsFixed(2)}'),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _onEditTransaction(tx)), IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _confirmDelete(tx.id))]),
                      ),
                    );
                  },
                ),
        ),
      ]),
      floatingActionButton: FloatingActionButton(onPressed: _onAddTransaction, child: const Icon(Icons.add)),
    );
  }
}
