import 'package:flutter/material.dart';

import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/report_repository.dart';
import 'expenses_screen.dart';
import 'cashbox_screen.dart';
import 'wallets_screen.dart';
import 'users_screen.dart';
import 'reports_screen.dart';
import 'attendance_screen.dart';
import 'settings_screen.dart';
import 'suppliers_screen.dart';
import 'purchases_screen.dart';

class HomeScreen extends StatefulWidget {
  final UserModel user;

  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ReportRepository _reportRepository =
  ReportRepository(DatabaseHelper.instance);

  Map<String, dynamic>? _salesReport;
  Map<String, dynamic>? _profitReport;
  Map<String, dynamic>? _cashboxReport;
  Map<String, dynamic>? _inventoryReport;
  Map<String, dynamic>? _walletsReport;

  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  String _money(dynamic value) {
    final amount = (value as num?)?.toDouble() ?? 0;
    final formatted =
    amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2);
    return '$formatted ${_tr('ر.ي', 'YER')}';
  }

  String _number(dynamic value) {
    final amount = (value as num?)?.toDouble() ?? 0;
    return amount.toStringAsFixed(
      amount.truncateToDouble() == amount ? 0 : 2,
    );
  }

  String _todayLabel() {
    final now = DateTime.now();
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    return '$day/$month/${now.year}';
  }

  Future<void> _loadData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

      final salesReport = await _reportRepository.getSalesReport(
        startDate: startOfDay,
        endDate: endOfDay,
      );

      final profitReport = await _reportRepository.getProfitReport(
        startDate: startOfDay,
        endDate: endOfDay,
      );

      final cashboxReport = await _reportRepository.getCashboxReport();
      final inventoryReport = await _reportRepository.getInventoryReport();
      final walletsReport = await _reportRepository.getWalletsReport();

      if (!mounted) return;

      setState(() {
        _salesReport = salesReport;
        _profitReport = profitReport;
        _cashboxReport = cashboxReport;
        _inventoryReport = inventoryReport;
        _walletsReport = walletsReport;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _openPage(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );

    if (!mounted) return;
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor:
      colorScheme.surfaceContainerHighest.withValues(alpha: 0.22),
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _tr('لوحة التحكم', 'Dashboard'),
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 19,
              ),
            ),
            Text(
              _todayLabel(),
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _tr('تحديث', 'Refresh'),
            onPressed: _isLoading ? null : _loadData,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingState(context);
    }

    if (_hasError) {
      return _buildErrorState(context);
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          14,
          14,
          14,
          22 + MediaQuery.of(context).padding.bottom,
        ),
        children: [
          _buildWelcomeCard(context),
          const SizedBox(height: 18),
          _buildSectionTitle(
            context,
            title: _tr('ملخص اليوم', 'Today Summary'),
            icon: Icons.insights_outlined,
          ),
          const SizedBox(height: 10),
          _buildSummaryGrid(context),
          const SizedBox(height: 20),
          _buildSectionTitle(
            context,
            title: _tr('اختصارات سريعة', 'Quick Actions'),
            icon: Icons.grid_view_rounded,
          ),
          const SizedBox(height: 10),
          _buildQuickActions(context),
          const SizedBox(height: 20),
          _buildSectionTitle(
            context,
            title: _tr('تنبيهات المخزون', 'Inventory Alerts'),
            icon: Icons.notifications_none_rounded,
          ),
          const SizedBox(height: 10),
          _buildAlertsSection(context),
        ],
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 14),
          Text(
            _tr(
              'جاري تجهيز لوحة التحكم...',
              'Preparing dashboard...',
            ),
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.18,
          ),
          Center(
            child: Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: colorScheme.error.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                color: colorScheme.error,
                size: 38,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _tr(
              'تعذر تحميل بيانات لوحة التحكم',
              'Could not load dashboard data',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _tr(
              'تحقق من البيانات ثم حاول مرة أخرى.',
              'Check the data and try again.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: FilledButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(_tr('إعادة المحاولة', 'Try Again')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final sales = _salesReport ?? {};

    final totalSales = (sales['total_sales'] as num?)?.toDouble() ?? 0;
    final invoiceCount = (sales['invoice_count'] as num?)?.toInt() ?? 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            colorScheme.primary,
            colorScheme.primary.withValues(alpha: 0.78),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.dashboard_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_tr('مرحباً', 'Welcome')} ${widget.user.fullName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _tr(
                        'نظرة سريعة على أداء اليوم',
                        'A quick look at today\'s performance',
                      ),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.80),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _tr('مبيعات اليوم', 'Today Sales'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _money(totalSales),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildHeroStat(
                  icon: Icons.receipt_long_rounded,
                  label: _tr('الفواتير', 'Invoices'),
                  value: '$invoiceCount',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildHeroStat(
                  icon: Icons.calendar_today_outlined,
                  label: _tr('التاريخ', 'Date'),
                  value: _todayLabel(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 17),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
      BuildContext context, {
        required String title,
        required IconData icon,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryGrid(BuildContext context) {
    final profit = _profitReport ?? {};
    final cashbox = _cashboxReport ?? {};
    final inventory = _inventoryReport ?? {};
    final wallets = _walletsReport ?? {};

    final items = <_SummaryItem>[
      _SummaryItem(
        label: _tr('الأرباح', 'Profits'),
        value: _money(profit['net_profit']),
        icon: Icons.savings_outlined,
      ),
      _SummaryItem(
        label: _tr('رصيد الخزنة', 'Cashbox'),
        value: _money(cashbox['current_balance']),
        icon: Icons.account_balance_wallet_outlined,
      ),
      _SummaryItem(
        label: _tr('رصيد المحافظ', 'Wallets'),
        value: _money(wallets['total_wallet_balance']),
        icon: Icons.wallet_outlined,
      ),
      _SummaryItem(
        label: _tr('قيمة المخزون', 'Inventory'),
        value: _money(inventory['inventory_value']),
        icon: Icons.inventory_2_outlined,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720 ? 4 : 2;
        const spacing = 10.0;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items
              .map(
                (item) => SizedBox(
              width: itemWidth,
              child: _buildSummaryCard(context, item),
            ),
          )
              .toList(),
        );
      },
    );
  }

  Widget _buildSummaryCard(
      BuildContext context,
      _SummaryItem item,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(minHeight: 126),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item.icon,
              color: colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 10,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = <_DashboardAction>[
      _DashboardAction(
        title: _tr('المشتريات', 'Purchases'),
        icon: Icons.local_shipping_outlined,
        screen: PurchasesScreen(user: widget.user),
      ),
      _DashboardAction(
        title: _tr('الموردين', 'Suppliers'),
        icon: Icons.store_outlined,
        screen: SuppliersScreen(user: widget.user),
      ),
      _DashboardAction(
        title: _tr('المصروفات', 'Expenses'),
        icon: Icons.money_off_csred_outlined,
        screen: ExpensesScreen(user: widget.user),
      ),
      _DashboardAction(
        title: _tr('الخزنة', 'Cashbox'),
        icon: Icons.savings_outlined,
        screen: CashboxScreen(user: widget.user),
      ),
      _DashboardAction(
        title: _tr('المحافظ', 'Wallets'),
        icon: Icons.wallet_outlined,
        screen: WalletsScreen(user: widget.user),
      ),
      _DashboardAction(
        title: _tr('الموظفون', 'Employees'),
        icon: Icons.people_alt_outlined,
        screen: UsersScreen(user: widget.user),
      ),
      _DashboardAction(
        title: _tr('التقارير', 'Reports'),
        icon: Icons.bar_chart_rounded,
        screen: ReportsScreen(user: widget.user),
      ),
      _DashboardAction(
        title: _tr('الحضور', 'Attendance'),
        icon: Icons.access_time_rounded,
        screen: AttendanceScreen(user: widget.user),
      ),
      _DashboardAction(
        title: _tr('الإعدادات', 'Settings'),
        icon: Icons.settings_outlined,
        screen: SettingsScreen(user: widget.user),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 800
            ? 5
            : width >= 520
            ? 4
            : 3;

        const spacing = 10.0;
        final itemWidth =
            (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: actions
              .map(
                (action) => SizedBox(
              width: itemWidth,
              child: _buildActionCard(
                context,
                action: action,
              ),
            ),
          )
              .toList(),
        );
      },
    );
  }

  Widget _buildActionCard(
      BuildContext context, {
        required _DashboardAction action,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openPage(action.screen),
        borderRadius: BorderRadius.circular(17),
        child: Ink(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.08),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  action.icon,
                  color: colorScheme.primary,
                  size: 22,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                action.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 10.5,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlertsSection(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final inventory = _inventoryReport ?? {};

    final lowStockCount =
        (inventory['low_stock_count'] as num?)?.toInt() ?? 0;
    final outOfStockCount =
        (inventory['out_of_stock_count'] as num?)?.toInt() ?? 0;

    if (lowStockCount == 0 && outOfStockCount == 0) {
      return _buildAlertCard(
        context,
        icon: Icons.check_circle_outline_rounded,
        title: _tr(
          'المخزون بحالة جيدة',
          'Inventory looks good',
        ),
        subtitle: _tr(
          'لا توجد تنبيهات تحتاج إلى متابعة الآن.',
          'There are no inventory alerts requiring attention.',
        ),
        tone: colorScheme.primary,
      );
    }

    return Column(
      children: [
        if (outOfStockCount > 0)
          _buildAlertCard(
            context,
            icon: Icons.error_outline_rounded,
            title: _tr(
              '$outOfStockCount منتجات نفدت من المخزون',
              '$outOfStockCount products out of stock',
            ),
            subtitle: _tr(
              'راجع هذه المنتجات وأعد توفيرها عند الحاجة.',
              'Review these products and restock when needed.',
            ),
            tone: colorScheme.error,
          ),
        if (outOfStockCount > 0 && lowStockCount > 0)
          const SizedBox(height: 9),
        if (lowStockCount > 0)
          _buildAlertCard(
            context,
            icon: Icons.warning_amber_rounded,
            title: _tr(
              '$lowStockCount منتجات منخفضة المخزون',
              '$lowStockCount low-stock products',
            ),
            subtitle: _tr(
              'تابع الكميات قبل الوصول إلى النفاد.',
              'Review quantities before they run out.',
            ),
            tone: const Color(0xFFF59E0B),
          ),
      ],
    );
  }

  Widget _buildAlertCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required Color tone,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: tone.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: tone,
              size: 22,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 10.5,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem {
  final String label;
  final String value;
  final IconData icon;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
  });
}

class _DashboardAction {
  final String title;
  final IconData icon;
  final Widget screen;

  const _DashboardAction({
    required this.title,
    required this.icon,
    required this.screen,
  });
}
