import '../../../../core/theme/retail_design.dart';
import 'package:provider/provider.dart';
import '../../../../core/store/store_provider.dart';
import '../../../../features/retail/presentation/customer_screen.dart';
import 'package:flutter/material.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import 'expenses_screen.dart';
import 'cashbox_screen.dart';
import 'wallets_screen.dart';
import 'users_screen.dart';
import 'reports_screen.dart';
import 'attendance_screen.dart';
import 'settings_screen.dart';
import 'suppliers_screen.dart';
import 'purchases_screen.dart';

class MoreScreen extends StatelessWidget {
  final UserModel user;

  const MoreScreen({super.key, required this.user});

  String _tr(BuildContext context, String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  @override
  Widget build(BuildContext context) {
    final order=context.watch<StoreProvider>().profile.visibleMenu;
    final items=<String,Widget>{
      'purchases':_buildMenuItem(context, icon: Icons.local_shipping, title: _tr(context, 'المشتريات', 'Purchases'), screen: PurchasesScreen(user: user)),
      'suppliers':_buildMenuItem(context, icon: Icons.store, title: _tr(context, 'الموردين', 'Suppliers'), screen: SuppliersScreen(user: user)),
      'customers':_buildMenuItem(context, icon: Icons.person_outline, title: _tr(context, 'العملاء', 'Customers'), screen: RetailCustomersScreen(user:user)),
      'expenses':_buildMenuItem(context, icon: Icons.money_off, title: _tr(context, 'المصروفات', 'Expenses'), screen: ExpensesScreen(user: user)),
      'cashbox':_buildMenuItem(context, icon: Icons.savings, title: _tr(context, 'الخزنة', 'Cashbox'), screen: CashboxScreen(user: user)),
      'wallets':_buildMenuItem(context, icon: Icons.wallet, title: _tr(context, 'المحافظ', 'Wallets'), screen: WalletsScreen(user: user)),
      'employees':_buildMenuItem(context, icon: Icons.people, title: _tr(context, 'الموظفون', 'Employees'), screen: UsersScreen(user: user)),
      'reports':_buildMenuItem(context, icon: Icons.bar_chart, title: _tr(context, 'التقارير', 'Reports'), screen: ReportsScreen(user: user)),
      'attendance':_buildMenuItem(context, icon: Icons.access_time, title: _tr(context, 'الحضور', 'Attendance'), screen: AttendanceScreen(user: user)),
      'settings':_buildMenuItem(context, icon: Icons.settings, title: _tr(context, 'الإعدادات', 'Settings'), screen: SettingsScreen(user: user)),
    };
    return Scaffold(
      appBar: AppBar(title: Text(_tr(context, 'المزيد', 'More'))),
      body: RetailWorkspace(child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(context).padding.bottom,
        ),
        children: [for(final key in order) items[key]!],
      )),
    );
  }

  Widget _buildMenuItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required Widget screen,
      }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: colorScheme.primary),
        ),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface),
        ),
        trailing: Icon(Icons.arrow_forward, size: 20, color: colorScheme.onSurfaceVariant),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
        },
      ),
    );
  }
}