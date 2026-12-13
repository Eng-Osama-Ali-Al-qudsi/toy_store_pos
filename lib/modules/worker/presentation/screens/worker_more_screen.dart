import '../../../../core/theme/retail_design.dart';
import 'package:flutter/material.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../manager/data/models/user_model.dart';
import 'worker_expenses_screen.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/rbac/permission.dart';
import '../../../../features/retail/data/retail_repository.dart';
import '../../../../features/retail/presentation/customer_screen.dart';
import 'worker_sync_screen.dart';
import 'worker_profile_screen.dart';
import 'worker_settings_screen.dart';

class WorkerMoreScreen extends StatelessWidget {
  final UserModel user;

  const WorkerMoreScreen({super.key, required this.user});

  String _tr(BuildContext context, String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_tr(context, 'المزيد', 'More'))),
      body: RetailList(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(context).padding.bottom,
        ),
        children: [
          Card(child:ListTile(leading:const Icon(Icons.account_circle_outlined),title:Text(user.fullName),subtitle:Text(_tr(context,'الحساب الحالي','Current account')))),
          FutureBuilder<bool>(future:DatabaseHelper.instance.database.then((db)=>RetailRepository.allowed(db,Permission.viewCustomers)),builder:(context,s)=>s.data==true?_buildMenuItem(context,icon:Icons.people_outline,color:Theme.of(context).colorScheme.primary,title:_tr(context,'العملاء والآجل','Customers & credit'),screen:RetailCustomersScreen(user:user)):const SizedBox.shrink()),
          // ✅ المصروفات
          _buildMenuItem(
            context,
            icon: Icons.money_off,
            color: const Color(0xFFF44336),
            title: _tr(context, 'المصروفات', 'Expenses'),
            screen: WorkerExpensesScreen(user: user),
          ),
          // ✅ المزامنة (كانت خطأ مكتوبة "الإعدادات")
          _buildMenuItem(
            context,
            icon: Icons.sync,
            color: const Color(0xFF4CAF50),
            title: _tr(context, 'المزامنة', 'Sync'),
            screen: WorkerSyncScreen(user: user),
          ),
          // ✅ حسابي
          _buildMenuItem(
            context,
            icon: Icons.person,
            color: const Color(0xFF2196F3),
            title: _tr(context, 'حسابي', 'My Account'),
            screen: WorkerProfileScreen(user: user),
          ),
          // ✅ الإعدادات
          _buildMenuItem(
            context,
            icon: Icons.settings,
            color: const Color(0xFF607D8B),
            title: _tr(context, 'الإعدادات', 'Settings'),
            screen: WorkerSettingsScreen(user: user),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
      BuildContext context, {
        required IconData icon,
        required Color color,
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
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        trailing: Icon(Icons.arrow_forward, size: 20, color: colorScheme.onSurfaceVariant),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
        },
      ),
    );
  }
}