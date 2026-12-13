import '../../../../core/theme/retail_design.dart';
import '../../../../core/store/store_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/report_repository.dart';

class ReportsScreen extends StatefulWidget {
  final UserModel user;

  const ReportsScreen({super.key, required this.user});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final ReportRepository _reportRepository =
  ReportRepository(DatabaseHelper.instance);

  String _period = 'daily';
  String _reportType = 'comprehensive';

  Map<String, dynamic>? _reportData;

  bool _isLoading = true;
  bool _hasError = false;
  bool _isGeneratingPdf = false;

  DateTimeRange? _customRange;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  double _asDouble(dynamic value) {
    return (value as num?)?.toDouble() ?? 0;
  }


  String _number(dynamic value) {
    final amount = _asDouble(value);
    return amount.toStringAsFixed(
      amount.truncateToDouble() == amount ? 0 : 2,
    );
  }

  String _money(dynamic value) {
    return '${_number(value)} ${_tr('ر.ي', 'YER')}';
  }

  String _date(DateTime value) {
    return '${value.day.toString().padLeft(2, '0')}/'
        '${value.month.toString().padLeft(2, '0')}/'
        '${value.year}';
  }

  DateTimeRange _getDateRange() {
    final now = DateTime.now();

    switch (_period) {
      case 'daily':
        return DateTimeRange(
          start: DateTime(now.year, now.month, now.day),
          end: DateTime(now.year, now.month, now.day, 23, 59, 59),
        );

      case 'yesterday':
        final yesterday = now.subtract(const Duration(days: 1));

        return DateTimeRange(
          start: DateTime(
            yesterday.year,
            yesterday.month,
            yesterday.day,
          ),
          end: DateTime(
            yesterday.year,
            yesterday.month,
            yesterday.day,
            23,
            59,
            59,
          ),
        );

      case 'weekly':
        return DateTimeRange(
          start: now.subtract(Duration(days: now.weekday - 1)),
          end: now.add(Duration(days: 7 - now.weekday)),
        );

      case 'monthly':
        return DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end: DateTime(now.year, now.month + 1, 0, 23, 59, 59),
        );

      case 'yearly':
        return DateTimeRange(
          start: DateTime(now.year, 1, 1),
          end: DateTime(now.year, 12, 31, 23, 59, 59),
        );

      case 'custom':
        if (_customRange != null) {
          return DateTimeRange(
            start: DateTime(
              _customRange!.start.year,
              _customRange!.start.month,
              _customRange!.start.day,
            ),
            end: DateTime(
              _customRange!.end.year,
              _customRange!.end.month,
              _customRange!.end.day,
              23,
              59,
              59,
            ),
          );
        }

        return DateTimeRange(
          start: DateTime(now.year, now.month, now.day),
          end: DateTime(now.year, now.month, now.day, 23, 59, 59),
        );

      default:
        return DateTimeRange(
          start: DateTime(now.year, now.month, now.day),
          end: DateTime(now.year, now.month, now.day, 23, 59, 59),
        );
    }
  }

  Future<void> _loadReport() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final range = _getDateRange();

      final salesReport = await _reportRepository.getSalesReport(
        startDate: range.start,
        endDate: range.end,
      );

      final profitReport = await _reportRepository.getProfitReport(
        startDate: range.start,
        endDate: range.end,
      );

      final expensesReport = await _reportRepository.getExpensesReport(
        startDate: range.start,
        endDate: range.end,
      );

      final cashboxReport = await _reportRepository.getCashboxReport();
      final inventoryReport = await _reportRepository.getInventoryReport();
      final walletsReport = await _reportRepository.getWalletsReport();

      if (!mounted) return;

      setState(() {
        _reportData = {
          'range': range,
          'sales': salesReport,
          'profit': profitReport,
          'expenses': expensesReport,
          'cashbox': cashboxReport,
          'inventory': inventoryReport,
          'wallets': walletsReport,
        };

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

  Future<void> _pickCustomDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _customRange ??
          DateTimeRange(
            start: DateTime.now(),
            end: DateTime.now(),
          ),
    );

    if (picked != null && mounted) {
      setState(() {
        _customRange = picked;
        _period = 'custom';
      });

      await _loadReport();
    }
  }

  String _getReportTypeLabel() {
    switch (_reportType) {
      case 'comprehensive':
        return _tr('التقرير الشامل', 'Comprehensive');

      case 'sales':
        return _tr('المبيعات', 'Sales');

      case 'profit':
        return _tr('الأرباح', 'Profits');

      case 'expenses':
        return _tr('المصروفات', 'Expenses');

      case 'cashbox':
        return _tr('الصندوق', 'Cashbox');

      case 'wallets':
        return _tr('المحافظ', 'Wallets');

      case 'inventory':
        return _tr('المخزون', 'Inventory');

      default:
        return _tr('التقرير الشامل', 'Comprehensive');
    }
  }

  String _getPeriodLabel() {
    switch (_period) {
      case 'daily':
        return _tr('اليوم', 'Today');

      case 'yesterday':
        return _tr('أمس', 'Yesterday');

      case 'weekly':
        return _tr('هذا الأسبوع', 'This week');

      case 'monthly':
        return _tr('هذا الشهر', 'This month');

      case 'yearly':
        return _tr('هذه السنة', 'This year');

      case 'custom':
        return _tr('فترة مخصصة', 'Custom period');

      default:
        return _tr('اليوم', 'Today');
    }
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
              _tr('التقارير', 'Reports'),
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 19,
              ),
            ),
            Text(
              _getPeriodLabel(),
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
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _isLoading ? null : _loadReport,
            tooltip: _tr('تحديث', 'Refresh'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RetailWorkspace(child: _buildBody(context)),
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
      onRefresh: _loadReport,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          14,
          14,
          14,
          22 + MediaQuery.of(context).padding.bottom,
        ),
        children: [
          _buildOverviewCard(context),
          const SizedBox(height: 14),
          _buildPeriodSection(context),
          const SizedBox(height: 12),
          _buildReportTypeSection(context),
          const SizedBox(height: 14),
          _buildExportButton(context),
          const SizedBox(height: 20),
          _buildSectionTitle(
            context,
            title: _getReportTypeLabel(),
            icon: Icons.assessment_outlined,
          ),
          const SizedBox(height: 10),
          _buildReportContent(context),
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
              'جاري إعداد التقرير...',
              'Preparing report...',
            ),
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: _loadReport,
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
                Icons.insert_chart_outlined_rounded,
                color: colorScheme.error,
                size: 38,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _tr(
              'تعذر تحميل التقرير',
              'Could not load report',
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
              'حاول التحديث مرة أخرى.',
              'Try refreshing again.',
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
              onPressed: _loadReport,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(_tr('إعادة المحاولة', 'Try Again')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final data = _reportData ?? {};

    final sales =
        data['sales'] as Map<String, dynamic>? ?? <String, dynamic>{};

    final profit =
        data['profit'] as Map<String, dynamic>? ?? <String, dynamic>{};

    final expenses =
        data['expenses'] as Map<String, dynamic>? ?? <String, dynamic>{};

    final range = data['range'] as DateTimeRange? ?? _getDateRange();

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
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.analytics_rounded,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getReportTypeLabel(),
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
                      '${_date(range.start)}  →  ${_date(range.end)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildHeroMetric(
                  label: _tr('المبيعات', 'Sales'),
                  value: _money(sales['total_sales']),
                  icon: Icons.trending_up_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildHeroMetric(
                  label: _tr('صافي الربح', 'Net profit'),
                  value: _money(profit['net_profit']),
                  icon: Icons.savings_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildHeroMetric(
            label: _tr('المصروفات', 'Expenses'),
            value: _money(expenses['total_expenses']),
            icon: Icons.money_off_csred_outlined,
            fullWidth: true,
          ),
        ],
      ),
    );
  }

  Widget _buildHeroMetric({
    required String label,
    required String value,
    required IconData icon,
    bool fullWidth = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 18,
          ),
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
                const SizedBox(height: 2),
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

  Widget _buildPeriodSection(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSmallSectionHeader(
            context,
            icon: Icons.calendar_month_outlined,
            title: _tr('الفترة الزمنية', 'Time Period'),
            subtitle: _tr(
              'اختر الفترة التي تريد تحليلها',
              'Choose the period you want to analyze',
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              _buildPeriodChip(
                context,
                'daily',
                _tr('اليوم', 'Today'),
              ),
              _buildPeriodChip(
                context,
                'yesterday',
                _tr('أمس', 'Yesterday'),
              ),
              _buildPeriodChip(
                context,
                'weekly',
                _tr('الأسبوع', 'Week'),
              ),
              _buildPeriodChip(
                context,
                'monthly',
                _tr('الشهر', 'Month'),
              ),
              _buildPeriodChip(
                context,
                'yearly',
                _tr('السنة', 'Year'),
              ),
              _buildPeriodChip(
                context,
                'custom',
                _tr('مخصص', 'Custom'),
              ),
            ],
          ),
          if (_period == 'custom' && _customRange != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.date_range_rounded,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_date(_customRange!.start)}  →  '
                          '${_date(_customRange!.end)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _pickCustomDateRange,
                    child: Text(
                      _tr('تغيير', 'Change'),
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPeriodChip(
      BuildContext context,
      String value,
      String label,
      ) {
    final isSelected = _period == value;
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () async {
        if (value == 'custom') {
          await _pickCustomDateRange();
        } else {
          setState(() => _period = value);
          await _loadReport();
        }
      },
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: RetailDesign.motion(context),
        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outline.withValues(alpha: 0.14),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? colorScheme.onPrimary
                : colorScheme.onSurface,
            fontSize: 11,
            fontWeight:
            isSelected ? FontWeight.w900 : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildReportTypeSection(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final types = <_ReportTypeItem>[
      _ReportTypeItem(
        value: 'comprehensive',
        label: _tr('شامل', 'All'),
        icon: Icons.dashboard_outlined,
      ),
      _ReportTypeItem(
        value: 'sales',
        label: _tr('المبيعات', 'Sales'),
        icon: Icons.trending_up_rounded,
      ),
      _ReportTypeItem(
        value: 'profit',
        label: _tr('الأرباح', 'Profits'),
        icon: Icons.savings_outlined,
      ),
      _ReportTypeItem(
        value: 'expenses',
        label: _tr('المصروفات', 'Expenses'),
        icon: Icons.money_off_csred_outlined,
      ),
      _ReportTypeItem(
        value: 'cashbox',
        label: _tr('الصندوق', 'Cashbox'),
        icon: Icons.account_balance_wallet_outlined,
      ),
      _ReportTypeItem(
        value: 'wallets',
        label: _tr('المحافظ', 'Wallets'),
        icon: Icons.wallet_outlined,
      ),
      _ReportTypeItem(
        value: 'inventory',
        label: _tr('المخزون', 'Inventory'),
        icon: Icons.inventory_2_outlined,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSmallSectionHeader(
            context,
            icon: Icons.analytics_outlined,
            title: _tr('نوع التقرير', 'Report Type'),
            subtitle: _tr(
              'اعرض القسم الذي تحتاجه فقط',
              'Show only the section you need',
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 620 ? 4 : 3;
              const spacing = 8.0;

              final itemWidth =
                  (constraints.maxWidth -
                      spacing * (columns - 1)) /
                      columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: types
                    .map(
                      (item) => SizedBox(
                    width: itemWidth,
                    child: _buildTypeCard(
                      context,
                      item,
                    ),
                  ),
                )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTypeCard(
      BuildContext context,
      _ReportTypeItem item,
      ) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = _reportType == item.value;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() => _reportType = item.value);
        },
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 11,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primary.withValues(alpha: 0.09)
                : colorScheme.surfaceContainerHighest.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary.withValues(alpha: 0.35)
                  : colorScheme.outline.withValues(alpha: 0.07),
            ),
          ),
          child: Column(
            children: [
              Icon(
                item.icon,
                size: 21,
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 6),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurface,
                  fontSize: 10,
                  fontWeight:
                  isSelected ? FontWeight.w900 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSmallSectionHeader(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: colorScheme.primary,
            size: 19,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 9.5,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExportButton(BuildContext context) {
    return SizedBox(
      height: 50,
      child: FilledButton.icon(
        onPressed: _isGeneratingPdf ? null : _generatePdf,
        icon: _isGeneratingPdf
            ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
          ),
        )
            : const Icon(Icons.picture_as_pdf_outlined),
        label: Text(
          _isGeneratingPdf
              ? _tr('جاري إنشاء PDF...', 'Generating PDF...')
              : _tr('تصدير التقرير PDF', 'Export Report PDF'),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
        ),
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
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportContent(BuildContext context) {
    final data = _reportData;

    if (data == null) {
      return const SizedBox.shrink();
    }

    final sales =
        data['sales'] as Map<String, dynamic>? ?? <String, dynamic>{};

    final profit =
        data['profit'] as Map<String, dynamic>? ?? <String, dynamic>{};

    final expenses =
        data['expenses'] as Map<String, dynamic>? ?? <String, dynamic>{};

    final cashbox =
        data['cashbox'] as Map<String, dynamic>? ?? <String, dynamic>{};

    final wallets =
        data['wallets'] as Map<String, dynamic>? ?? <String, dynamic>{};

    final inventory =
        data['inventory'] as Map<String, dynamic>? ?? <String, dynamic>{};

    List<_ReportMetric> metrics = [];

    switch (_reportType) {
      case 'comprehensive':
        metrics = [
          _ReportMetric(
            label: _tr('إجمالي المبيعات', 'Total Sales'),
            value: sales['total_sales'],
            icon: Icons.trending_up_rounded,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('صافي الأرباح', 'Net Profit'),
            value: profit['net_profit'],
            icon: Icons.savings_outlined,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('إجمالي المصروفات', 'Total Expenses'),
            value: expenses['total_expenses'],
            icon: Icons.money_off_csred_outlined,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('رصيد الصندوق', 'Cashbox Balance'),
            value: cashbox['current_balance'],
            icon: Icons.account_balance_wallet_outlined,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('رصيد المحافظ', 'Wallet Balance'),
            value: wallets['total_wallet_balance'],
            icon: Icons.wallet_outlined,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('قيمة المخزون', 'Inventory Value'),
            value: inventory['inventory_value'],
            icon: Icons.inventory_2_outlined,
            isMoney: true,
          ),
        ];
        break;

      case 'sales':
        metrics = [
          _ReportMetric(
            label: _tr('إجمالي المبيعات', 'Total Sales'),
            value: sales['total_sales'],
            icon: Icons.trending_up_rounded,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('عدد الفواتير', 'Invoice Count'),
            value: sales['invoice_count'],
            icon: Icons.receipt_long_outlined,
            isMoney: false,
          ),
          _ReportMetric(
            label: _tr('مقبوضات فواتير الفترة - نقد', 'Invoice cohort cash receipts'),
            value: sales['cash_total'],
            icon: Icons.payments_outlined,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('مقبوضات فواتير الفترة - محافظ', 'Invoice cohort wallet receipts'),
            value: sales['wallet_total'],
            icon: Icons.wallet_outlined,
            isMoney: true,
          ),
        ];
        break;

      case 'profit':
        metrics = [
          _ReportMetric(
            label: _tr('إجمالي الربح', 'Total Profit'),
            value: profit['total_profit'],
            icon: Icons.savings_outlined,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('المصروفات', 'Expenses'),
            value: profit['total_expenses'],
            icon: Icons.money_off_csred_outlined,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('صافي الربح', 'Net Profit'),
            value: profit['net_profit'],
            icon: Icons.trending_up_rounded,
            isMoney: true,
          ),
        ];
        break;

      case 'expenses':
        metrics = [
          _ReportMetric(
            label: _tr('إجمالي المصروفات', 'Total Expenses'),
            value: expenses['total_expenses'],
            icon: Icons.money_off_csred_outlined,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('عدد المصروفات', 'Expense Count'),
            value: expenses['expense_count'],
            icon: Icons.receipt_long_outlined,
            isMoney: false,
          ),
        ];
        break;

      case 'cashbox':
        metrics = [
          _ReportMetric(
            label: _tr('الرصيد الحالي', 'Current Balance'),
            value: cashbox['current_balance'],
            icon: Icons.account_balance_wallet_outlined,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('الإيداعات', 'Deposits'),
            value: cashbox['total_deposits'],
            icon: Icons.south_west_rounded,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('السحوبات', 'Withdrawals'),
            value: cashbox['total_withdrawals'],
            icon: Icons.north_east_rounded,
            isMoney: true,
          ),
        ];
        break;

      case 'wallets':
        metrics = [
          _ReportMetric(
            label: _tr('إجمالي الرصيد', 'Total Balance'),
            value: wallets['total_wallet_balance'],
            icon: Icons.wallet_outlined,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('عدد المحافظ', 'Wallet Count'),
            value: wallets['wallet_count'],
            icon: Icons.account_balance_wallet_outlined,
            isMoney: false,
          ),
        ];
        break;

      case 'inventory':
        metrics = [
          _ReportMetric(
            label: _tr('عدد المنتجات', 'Product Count'),
            value: inventory['product_count'],
            icon: Icons.inventory_2_outlined,
            isMoney: false,
          ),
          _ReportMetric(
            label: _tr('قيمة المخزون', 'Inventory Value'),
            value: inventory['inventory_value'],
            icon: Icons.inventory_2_outlined,
            isMoney: true,
          ),
          _ReportMetric(
            label: _tr('منخفض المخزون', 'Low Stock'),
            value: inventory['low_stock_count'],
            icon: Icons.warning_amber_rounded,
            isMoney: false,
          ),
          _ReportMetric(
            label: _tr('نفذ المخزون', 'Out of Stock'),
            value: inventory['out_of_stock_count'],
            icon: Icons.error_outline_rounded,
            isMoney: false,
          ),
        ];
        break;
    }

    if (_reportType == 'sales' || _reportType == 'comprehensive') {
      for (final row in (sales['credit_balances'] as List? ?? const [])) {
        final currency = row['currency'];
        metrics.addAll([
          _ReportMetric(label: '${_tr('الدين الحالي (V7)', 'Current V7 debt')} — $currency', value: (row['outstanding_minor'] as num)/100, icon: Icons.pending_actions, isMoney: false),
          _ReportMetric(label: '${_tr('المتأخر الحالي (V7)', 'Current V7 overdue')} — $currency', value: (row['overdue_minor'] as num)/100, icon: Icons.schedule, isMoney: false),
        ]);
      }
      for (final row in (sales['credit_receipts'] as List? ?? const [])) {
        metrics.add(_ReportMetric(label: '${_tr('سندات قبض الفترة قبل المرتجعات', 'Period receipts before refunds')} — ${row['currency']}', value: (row['amount_minor'] as num)/100, icon: Icons.receipt_long, isMoney: false));
      }
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720 ? 3 : 2;
        const spacing = 10.0;

        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) /
                columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: metrics
              .map(
                (metric) => SizedBox(
              width: itemWidth,
              child: _buildMetricCard(
                context,
                metric,
              ),
            ),
          )
              .toList(),
        );
      },
    );
  }

  Widget _buildMetricCard(
      BuildContext context,
      _ReportMetric metric,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(minHeight: 128),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.04),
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
              metric.icon,
              color: colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            metric.label,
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
            metric.isMoney
                ? _money(metric.value)
                : _number(metric.value),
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

  // ===== PDF Generation =====
  Future<void> _generatePdf() async {
    setState(() => _isGeneratingPdf = true);

    try {
      final data = _reportData;

      if (data == null) return;

      final range = data['range'] as DateTimeRange;

      final sales =
          data['sales'] as Map<String, dynamic>? ?? <String, dynamic>{};

      final profit =
          data['profit'] as Map<String, dynamic>? ?? <String, dynamic>{};

      final expenses =
          data['expenses'] as Map<String, dynamic>? ?? <String, dynamic>{};

      final cashbox =
          data['cashbox'] as Map<String, dynamic>? ?? <String, dynamic>{};

      final wallets =
          data['wallets'] as Map<String, dynamic>? ?? <String, dynamic>{};

      final inventory =
          data['inventory'] as Map<String, dynamic>? ?? <String, dynamic>{};

      final isArabic = AppLocalizations.of(context).isArabic;

      final fontData =
      await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf');

      final fontDataBold =
      await rootBundle.load('assets/fonts/NotoNaskhArabic-SemiBold.ttf');

      final arabicFont = pw.Font.ttf(fontData);
      final arabicFontBold = pw.Font.ttf(fontDataBold);

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection:
          isArabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
          theme: pw.ThemeData.withFont(
            base: arabicFont,
            bold: arabicFontBold,
          ),
          build: (context) => [
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: PdfColors.green700,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    StoreProvider.current.name,
                    style: const pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                  pw.Text(
                    _getReportTypeLabel(),
                    style: const pw.TextStyle(
                      fontSize: 16,
                      color: PdfColors.white,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              '${_tr('من', 'From')}: '
                  '${range.start.day}/${range.start.month}/${range.start.year}  '
                  '${_tr('إلى', 'To')}: '
                  '${range.end.day}/${range.end.month}/${range.end.year}',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.Text(
              '${_tr('تاريخ الإنشاء', 'Generated')}: '
                  '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} '
                  '${DateTime.now().hour}:${DateTime.now().minute}',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.Divider(),
            pw.SizedBox(height: 16),
            pw.Text(
              _tr('الملخص المالي', 'Financial Summary'),
              style: const pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: [
                _tr('البند', 'Item'),
                _tr('القيمة', 'Value'),
              ],
              data: [
                [
                  _tr('إجمالي المبيعات', 'Total Sales'),
                  '${sales['total_sales'] ?? 0}',
                ],
                [
                  _tr('عدد الفواتير', 'Invoice Count'),
                  '${sales['invoice_count'] ?? 0}',
                ],
                [
                  _tr('إجمالي المصروفات', 'Total Expenses'),
                  '${expenses['total_expenses'] ?? 0}',
                ],
                [
                  _tr('صافي الربح', 'Net Profit'),
                  '${profit['net_profit'] ?? 0}',
                ],
                [
                  _tr('رصيد الصندوق', 'Cashbox Balance'),
                  '${cashbox['current_balance'] ?? 0}',
                ],
                [
                  _tr('رصيد المحافظ', 'Wallet Balance'),
                  '${wallets['total_wallet_balance'] ?? 0}',
                ],
                [
                  _tr('قيمة المخزون', 'Inventory Value'),
                  '${inventory['inventory_value'] ?? 0}',
                ],
              ],
              headerStyle: const pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              cellStyle: const pw.TextStyle(fontSize: 11),
              headerDecoration:
              const pw.BoxDecoration(color: PdfColors.green700),
              cellAlignment: pw.Alignment.centerRight,
            ),
            pw.SizedBox(height: 20),
            pw.Divider(),
            pw.Center(
              child: pw.Text(
                _tr('نهاية التقرير', 'End of Report'),
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey,
                ),
              ),
            ),
          ],
          footer: (context) => pw.Align(
            alignment: pw.Alignment.center,
            child: pw.Text(
              '${_tr('صفحة', 'Page')} '
                  '${context.pageNumber}/${context.pagesCount}',
              style: const pw.TextStyle(
                fontSize: 9,
                color: PdfColors.grey,
              ),
            ),
          ),
        ),
      );

      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_tr('فشل إنشاء التقرير', 'Failed to generate report')}: $e',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGeneratingPdf = false);
      }
    }
  }
}

class _ReportMetric {
  final String label;
  final dynamic value;
  final IconData icon;
  final bool isMoney;

  const _ReportMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.isMoney,
  });
}

class _ReportTypeItem {
  final String value;
  final String label;
  final IconData icon;

  const _ReportTypeItem({
    required this.value,
    required this.label,
    required this.icon,
  });
}
