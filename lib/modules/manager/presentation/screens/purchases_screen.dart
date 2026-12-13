import '../../../../core/theme/retail_design.dart';
import 'package:flutter/material.dart';

import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/purchase_repository.dart';
import 'purchase_form_screen.dart';
import 'purchase_detail_screen.dart';

class PurchasesScreen extends StatefulWidget {
  final UserModel user;

  const PurchasesScreen({super.key, required this.user});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen>
    with SingleTickerProviderStateMixin {
  final PurchaseRepository _purchaseRepository =
  PurchaseRepository(DatabaseHelper.instance);

  List<Map<String, dynamic>> _allPurchases = [];
  Map<String, dynamic> _stats = {};

  bool _isLoading = true;
  String? _errorMessage;
  String _filterStatus = 'all';
  String _searchQuery = '';

  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.025),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    _loadData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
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

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> _loadData({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else if (mounted) {
      setState(() => _errorMessage = null);
    }

    try {
      final results = await Future.wait<dynamic>([
        _purchaseRepository.getAllPurchases(),
        _purchaseRepository.getPurchasesStats(),
      ]);

      if (!mounted) return;

      setState(() {
        _allPurchases =
        results[0] as List<Map<String, dynamic>>;
        _stats = results[1] as Map<String, dynamic>;
        _isLoading = false;
      });

      _animationController.value = 1.0;
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = _tr(
          'تعذر تحميل المشتريات. حاول مرة أخرى.',
          'Could not load purchases. Please try again.',
        );
      });
    }
  }

  List<Map<String, dynamic>> get _visiblePurchases {
    final query = _searchQuery.trim().toLowerCase();

    return _allPurchases.where((purchase) {
      final status = (purchase['status'] as String? ?? 'draft');
      final number =
      (purchase['purchase_number'] as String? ?? '').toLowerCase();
      final supplier =
      (purchase['supplier_name'] as String? ?? '').toLowerCase();
      final notes =
      (purchase['notes'] as String? ?? '').toLowerCase();

      final matchesStatus =
          _filterStatus == 'all' || status == _filterStatus;

      final matchesSearch = query.isEmpty ||
          number.contains(query) ||
          supplier.contains(query) ||
          notes.contains(query);

      return matchesStatus && matchesSearch;
    }).toList();
  }

  int _countByStatus(String status) {
    return _allPurchases.where((purchase) {
      return (purchase['status'] as String? ?? 'draft') == status;
    }).length;
  }

  Future<void> _openAddPurchase() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PurchaseFormScreen(user: widget.user),
      ),
    );

    if (result == true && mounted) {
      await _loadData(showLoader: false);
    }
  }

  Future<void> _openDetail(Map<String, dynamic> purchase) async {
    final id = purchase['id'] as int?;
    if (id == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PurchaseDetailScreen(
          user: widget.user,
          purchaseId: id,
        ),
      ),
    );

    if (mounted) {
      await _loadData(showLoader: false);
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'draft':
        return _tr('مسودة', 'Draft');
      case 'sent':
        return _tr('مرسل', 'Sent');
      case 'received':
        return _tr('مستلم', 'Received');
      case 'canceled':
        return _tr('ملغى', 'Canceled');
      default:
        return status;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'draft':
        return Icons.edit_note_rounded;
      case 'sent':
        return Icons.send_rounded;
      case 'received':
        return Icons.check_circle_outline_rounded;
      case 'canceled':
        return Icons.cancel_outlined;
      default:
        return Icons.receipt_long_outlined;
    }
  }

  Color _getStatusTone(
      BuildContext context,
      String status,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (status) {
      case 'received':
        return colorScheme.primary;
      case 'sent':
        return const Color(0xFFF59E0B);
      case 'canceled':
        return colorScheme.error;
      case 'draft':
      default:
        return colorScheme.onSurfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final purchases = _visiblePurchases;

    return Scaffold(
      backgroundColor:
      colorScheme.surfaceContainerHighest.withValues(alpha: 0.22),
      appBar: AppBar(
        title: Text(
          _tr('المشتريات', 'Purchases'),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: _tr('تحديث', 'Refresh'),
            onPressed: _isLoading
                ? null
                : () => _loadData(showLoader: false),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddPurchase,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          _tr('شراء جديد', 'New Purchase'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: RetailWorkspace(child: _buildBody(context, purchases)),
    );
  }

  Widget _buildBody(
      BuildContext context,
      List<Map<String, dynamic>> purchases,
      ) {
    if (_isLoading) {
      return _buildLoadingState(context);
    }

    if (_errorMessage != null) {
      return _buildErrorState(context);
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: RefreshIndicator(
          onRefresh: () => _loadData(showLoader: false),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                  child: _buildSummaryCard(context),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: _buildSearchField(context),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                  child: _buildStatusFilters(context),
                ),
              ),
              if (purchases.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(context),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    14,
                    0,
                    14,
                    96 + MediaQuery.of(context).padding.bottom,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        return _AnimatedPurchaseCard(
                          index: index,
                          child: _buildPurchaseCard(
                            context,
                            purchases[index],
                          ),
                        );
                      },
                      childCount: purchases.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: colorScheme.primary),
          const SizedBox(height: 14),
          Text(
            _tr(
              'جاري تحميل المشتريات...',
              'Loading purchases...',
            ),
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 13,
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
      onRefresh: () => _loadData(showLoader: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.17,
          ),
          Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: colorScheme.error.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                color: colorScheme.error,
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _errorMessage ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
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

  Widget _buildSummaryCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final totalAmount =
        (_stats['total_amount'] as num?)?.toDouble() ?? 0;
    final totalCount =
        (_stats['total_count'] as num?)?.toInt() ?? _allPurchases.length;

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
            color: colorScheme.primary.withValues(alpha: 0.20),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.shopping_cart_checkout_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _tr('ملخص المشتريات', 'Purchases Summary'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _tr('إجمالي الأوامر (جميع الحالات)', 'Orders total (all statuses)'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.80),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: totalAmount,
            ),
            duration: const Duration(milliseconds: 750),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return Text(
                _money(value),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                ),
              );
            },
          ),
          for (final note in (_stats['credit_notes'] as List? ?? const []))
            Padding(padding:const EdgeInsets.only(top:8),child:Text('${_tr('إشعارات دائنة مرحلة','Posted credit notes')}: ${((note['amount_minor'] as int)/100).toStringAsFixed(2)} ${note['currency']}',style:const TextStyle(color:Colors.white))),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMiniStat(
                  icon: Icons.receipt_long_outlined,
                  label: _tr('العدد', 'Count'),
                  value: '$totalCount',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMiniStat(
                  icon: Icons.check_circle_outline_rounded,
                  label: _tr('مستلمة', 'Received'),
                  value: '${_countByStatus('received')}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMiniStat(
                  icon: Icons.send_rounded,
                  label: _tr('مرسلة', 'Sent'),
                  value: '${_countByStatus('sent')}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.76),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.10),
        ),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() => _searchQuery = value);
        },
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.search_rounded,
            color: colorScheme.primary,
          ),
          hintText: _tr(
            'ابحث برقم الشراء أو المورد...',
            'Search purchase number or supplier...',
          ),
          hintStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusFilters(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip(
            context,
            'all',
            _tr('الكل', 'All'),
            Icons.list_alt_rounded,
            _allPurchases.length,
          ),
          _buildFilterChip(
            context,
            'draft',
            _tr('مسودة', 'Draft'),
            Icons.edit_note_rounded,
            _countByStatus('draft'),
          ),
          _buildFilterChip(
            context,
            'sent',
            _tr('مرسل', 'Sent'),
            Icons.send_rounded,
            _countByStatus('sent'),
          ),
          _buildFilterChip(
            context,
            'received',
            _tr('مستلم', 'Received'),
            Icons.check_circle_outline_rounded,
            _countByStatus('received'),
          ),
          _buildFilterChip(
            context,
            'canceled',
            _tr('ملغى', 'Canceled'),
            Icons.cancel_outlined,
            _countByStatus('canceled'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
      BuildContext context,
      String value,
      String label,
      IconData icon,
      int count,
      ) {
    final colorScheme = Theme.of(context).colorScheme;
    final selected = _filterStatus == value;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: InkWell(
        onTap: () {
          setState(() => _filterStatus = value);
        },
        borderRadius: BorderRadius.circular(13),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color:
            selected ? colorScheme.primary : colorScheme.surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outline.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected
                    ? colorScheme.onPrimary
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface,
                  fontSize: 11,
                  fontWeight:
                  selected ? FontWeight.w900 : FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? colorScheme.onPrimary.withValues(alpha: 0.16)
                      : colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: selected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurfaceVariant,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPurchaseCard(
      BuildContext context,
      Map<String, dynamic> purchase,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    final status = purchase['status'] as String? ?? 'draft';
    final tone = _getStatusTone(context, status);
    final date =
        DateTime.tryParse(purchase['purchase_date'] as String? ?? '') ??
            DateTime.now();

    final supplierName =
    (purchase['supplier_name'] as String?)?.trim();
    final purchaseNumber =
        purchase['purchase_number'] as String? ??
            _tr('بدون رقم', 'No number');

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.09),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openDetail(purchase),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: tone.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _getStatusIcon(status),
                        color: tone,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            purchaseNumber,
                            textDirection: TextDirection.ltr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 12,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _formatDate(date),
                                style: TextStyle(
                                  color: colorScheme.onSurfaceVariant,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _money(purchase['total_amount']),
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  color: colorScheme.outline.withValues(alpha: 0.09),
                ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: tone.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getStatusIcon(status),
                            size: 14,
                            color: tone,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _getStatusLabel(status),
                            style: TextStyle(
                              color: tone,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (supplierName != null &&
                        supplierName.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_shipping_outlined,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                supplierName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: colorScheme.onSurfaceVariant,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const Spacer(),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 13,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final hasSearch = _searchQuery.trim().isNotEmpty;
    final isFiltered = _filterStatus != 'all';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasSearch || isFiltered
                    ? Icons.search_off_rounded
                    : Icons.shopping_cart_outlined,
                size: 38,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasSearch || isFiltered
                  ? _tr(
                'لا توجد نتائج مطابقة',
                'No matching purchases',
              )
                  : _tr(
                'لا توجد مشتريات حتى الآن',
                'No purchases yet',
              ),
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (!hasSearch && !isFiltered) ...[
              const SizedBox(height: 8),
              Text(
                _tr(
                  'ابدأ بإضافة أول عملية شراء للمخزون.',
                  'Add your first stock purchase to get started.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _openAddPurchase,
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  _tr('إضافة شراء', 'Add Purchase'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnimatedPurchaseCard extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedPurchaseCard({
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0,
        end: 1,
      ),
      duration: Duration(
        milliseconds: 300 + (index.clamp(0, 8) * 40),
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              0,
              12 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
