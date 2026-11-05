import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import 'home_screen.dart';
import 'sales_screen.dart';
import 'products_screen.dart';
import 'more_screen.dart';

class ManagerDashboardScreen extends StatefulWidget {
  final UserModel user;

  const ManagerDashboardScreen({super.key, required this.user});

  @override
  State<ManagerDashboardScreen> createState() => _ManagerDashboardScreenState();
}

class _ManagerDashboardScreenState extends State<ManagerDashboardScreen> {
  int _currentIndex = 0;
  late final List<Widget?> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(user: widget.user),
      null,
      null,
      null,
    ];
  }

  Widget _createScreen(int index) {
    switch (index) {
      case 0:
        return HomeScreen(user: widget.user);
      case 1:
        return SalesScreen(user: widget.user);
      case 2:
        return ProductsScreen(user: widget.user);
      case 3:
        return MoreScreen(user: widget.user);
      default:
        return const SizedBox.shrink();
    }
  }

  void _selectTab(int index) {
    if (index == _currentIndex) return;

    setState(() {
      _screens[index] ??= _createScreen(index);
      _currentIndex = index;
    });
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  // ✅ نافذة تأكيد الخروج
  Future<bool?> _showExitConfirmation() {
    final colorScheme = Theme.of(context).colorScheme;

    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorScheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.exit_to_app, color: colorScheme.error, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _tr('تأكيد الخروج', 'Confirm Exit'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _tr(
                'هل أنت متأكد من رغبتك في الخروج من التطبيق؟',
                'Are you sure you want to exit the app?',
              ),
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 18, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _tr(
                        'جميع بياناتك محفوظة تلقائياً',
                        'All your data is saved automatically',
                      ),
                      style: TextStyle(fontSize: 12, color: colorScheme.primary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              _tr('إلغاء', 'Cancel'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.exit_to_app, size: 18),
            label: Text(_tr('خروج', 'Exit')),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      // ✅ منع الخروج المباشر
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        // إذا كان المستخدم ليس في التبويب الأول → ارجع للتبويب الأول
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
          return;
        }

        // إذا كان في التبويب الأول → اعرض تأكيد الخروج
        final shouldExit = await _showExitConfirmation();
        if (shouldExit == true && mounted) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: List.generate(
            _screens.length,
            (index) => _screens[index] ?? const SizedBox.shrink(),
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _selectTab,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF2E7D32),
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.dashboard_outlined),
              activeIcon: const Icon(Icons.dashboard),
              label: l10n.home,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.shopping_cart_outlined),
              activeIcon: const Icon(Icons.shopping_cart),
              label: l10n.sales,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.inventory_2_outlined),
              activeIcon: const Icon(Icons.inventory_2),
              label: l10n.products,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.more_horiz),
              activeIcon: const Icon(Icons.more),
              label: l10n.more,
            ),
          ],
        ),
      ),
    );
  }
}