import 'package:flutter/material.dart';
import 'package:syrian_bank/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/employee.dart';
import '../../domain/usecases/login_usecase.dart';
import '../widgets/quick_action_card.dart';
import 'branches_screen.dart';
import 'customers_screen.dart';
import 'employees_screen.dart';
import 'login_screen.dart';
import 'reports_screen.dart';
import 'stock_packages_screen.dart';
import 'transactions_screen.dart';

class MainScreen extends StatelessWidget {
  final Employee employee;
  final LoginUseCase loginUseCase;

  const MainScreen({super.key, required this.employee, required this.loginUseCase});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.dashboard)),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primary),
              accountName: Text(employee.name),
              accountEmail: Text('ID: ${employee.id}'),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.person, size: 28),
              ),
            ),
            ListTile(leading: const Icon(Icons.account_tree_outlined), title: Text(l10n.branches), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BranchesScreen()))),
            ListTile(leading: const Icon(Icons.people_outline), title: Text(l10n.employees), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => EmployeesScreen(employee: employee)))),
            ListTile(leading: const Icon(Icons.person_outline), title: Text(l10n.customers), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CustomersScreen()))),
            ListTile(leading: const Icon(Icons.swap_horiz), title: Text(l10n.transactions), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TransactionsScreen(employee: employee)))),
            ListTile(leading: const Icon(Icons.inventory_2_outlined), title: Text(l10n.stockPackages), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => StockPackagesScreen(employee: employee)))),
            ListTile(leading: const Icon(Icons.assessment), title: Text(l10n.reports), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportsScreen()))),
            const Divider(height: 8),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(l10n.logout),
              onTap: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => LoginScreen(loginUseCase: loginUseCase)),
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.account_balance_wallet_outlined, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(employee.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 2),
                        Text(l10n.quickActions, style: TextStyle(color: Colors.white.withValues(alpha: 0.9))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  QuickActionCard(icon: Icons.add_circle_outline, title: l10n.addTransaction, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TransactionsScreen(employee: employee)))),
                  QuickActionCard(icon: Icons.person_outline, title: l10n.customers, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CustomersScreen()))),
                  QuickActionCard(icon: Icons.people_outline, title: l10n.employees, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => EmployeesScreen(employee: employee)))),
                  QuickActionCard(icon: Icons.assessment, title: l10n.reports, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportsScreen()))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
