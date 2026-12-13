import '../../../../core/store/receipt_presentation.dart';
import '../../../../shared/screens/receipt_preview_screen.dart';
import '../../../../core/theme/retail_design.dart';
import '../../../../core/store/store_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../manager/data/models/user_model.dart';
import '../../../manager/data/repositories/sale_repository.dart';

class WorkerMySalesScreen extends StatefulWidget {
  final UserModel user;

  const WorkerMySalesScreen({super.key, required this.user});

  @override
  State<WorkerMySalesScreen> createState() => WorkerMySalesScreenState();
}

class WorkerMySalesScreenState extends State<WorkerMySalesScreen>
    with SingleTickerProviderStateMixin {
  final SaleRepository _saleRepository =
  SaleRepository(DatabaseHelper.instance);

  List<Map<String, dynamic>> _sales = [];
  bool _isLoading = true;
  double _totalSales = 0;
  int _totalInvoices = 0;
  int? _openingSaleId;
  String _searchQuery = '';

  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.035),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutCubic,
      ),
    );

    _loadSales();
  }

  @override
  void dispose() {
    _entranceController.dispose();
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

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  List<Map<String, dynamic>> get _visibleSales {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _sales;

    return _sales.where((sale) {
      final invoice =
      (sale['invoice_number'] as String? ?? '').toLowerCase();
      final wallet = (sale['wallet_name'] as String? ?? '').toLowerCase();
      final payment =
      (sale['payment_method'] as String? ?? '').toLowerCase();
      return invoice.contains(q) ||
          wallet.contains(q) ||
          payment.contains(q);
    }).toList();
  }

  Future<void> refreshData() async {
    await _loadSales(showLoader: false);
  }

  Future<void> _loadSales({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final sales =
      await _saleRepository.getSalesByUserWithDetails(widget.user.id!);

      double total = 0;
      for (final sale in sales) {
        total += (sale['total_amount'] as num?)?.toDouble() ?? 0;
      }

      if (!mounted) return;

      setState(() {
        _sales = sales;
        _totalSales = total;
        _totalInvoices = sales.length;
        _isLoading = false;
      });

      _entranceController
        ..reset()
        ..forward();
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr(
              'تعذر تحميل المبيعات',
              'Could not load sales',
            ),
          ),
        ),
      );
    }
  }

  Future<List<Map<String, dynamic>>> _getSaleItemsWithProductDetails(
      int saleId,
      ) async {
    return _saleRepository.getSaleItemsWithProductDetails(saleId);
  }

  Future<void> _showSaleDetails(Map<String, dynamic> sale) async {
    final saleId = sale['id'] as int? ?? 0;
    if (saleId <= 0 || _openingSaleId != null) return;

    setState(() => _openingSaleId = saleId);

    try {
      final items = await _getSaleItemsWithProductDetails(saleId);

      if (!mounted) return;

      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.48),
        builder: (sheetContext) {
          return _SaleDetailsSheet(
            sale: sale,
            saleItems: items,
            user: widget.user,
            onPrint: () => _printInvoice(sale, items),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr(
              'تعذر تحميل تفاصيل الفاتورة',
              'Could not load invoice details',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _openingSaleId = null);
    }
  }

  Future<void> _printInvoice(
      Map<String, dynamic> sale,
      List<Map<String, dynamic>> items,
      ) async {
    try {
      final pdf = await _buildReceiptPdf(sale, items);

      final bytes = await pdf.save();
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReceiptPreviewScreen(bytes: bytes, invoice: sale['invoice_number'] as String? ?? '')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr(
              'تعذرت طباعة الفاتورة',
              'Could not print invoice',
            ),
          ),
        ),
      );
    }
  }

  Future<pw.Document> _buildReceiptPdf(
      Map<String, dynamic> sale,
      List<Map<String, dynamic>> items,
      ) async {
    final fontData =
    await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf');
    final fontDataBold =
    await rootBundle.load('assets/fonts/NotoNaskhArabic-SemiBold.ttf');

    final regularFont = pw.Font.ttf(fontData);
    final boldFont = pw.Font.ttf(fontDataBold);

    final pdf = pw.Document();
    final appearance = ReceiptPresentation.fromSale(sale);
    final logo = await appearance.logoBytes();

    final invoice = sale['invoice_number'] as String? ?? '';
    final saleDate =
        DateTime.tryParse(sale['sale_date'] as String? ?? '') ?? DateTime.now();
    final workerName =
        sale['worker_name'] as String? ?? widget.user.fullName;
    final paymentMethod = sale['payment_method'] as String? ?? 'cash';
    final walletName = sale['wallet_name'] as String?;
    final isCash = paymentMethod == 'cash';
    final total = (sale['total_amount'] as num?)?.toDouble() ?? 0;

    final dateStr =
        '${saleDate.year}/${saleDate.month.toString().padLeft(2, '0')}/${saleDate.day.toString().padLeft(2, '0')}';
    final timeStr =
        '${saleDate.hour.toString().padLeft(2, '0')}:${saleDate.minute.toString().padLeft(2, '0')}';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: regularFont,
          bold: boldFont,
        ),
        margin: const pw.EdgeInsets.symmetric(
          horizontal: 6,
          vertical: 8,
        ),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Center(
                child: pw.Column(
                  children: [
                    if (logo != null) pw.Image(pw.MemoryImage(logo), width: 45, height: 45, fit: pw.BoxFit.contain) else if (appearance.logoPath.isNotEmpty) pw.Text('الشعار المحفوظ غير متاح', style: const pw.TextStyle(fontSize: 7)),
                    pw.Text(
                      sale['store_name_snapshot'] as String? ?? '${StoreProvider.current.name} (هوية حالية)' ,
                      style: pw.TextStyle(
                        fontSize: appearance.headingSize,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      sale['store_address_snapshot'] as String? ?? '',
                      style: const pw.TextStyle(
                        fontSize: 8,
                        color: PdfColors.grey700,
                      ),
                    ),
                    pw.Text(
                      [sale['store_phone_snapshot'], sale['store_tax_snapshot']].where((v) => v != null && v.toString().isNotEmpty).join(' | '),
                      style: const pw.TextStyle(
                        fontSize: 7,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Divider(
                height: 1,
                thickness: 0.5,
                color: PdfColors.grey500,
                borderStyle: pw.BorderStyle.dashed,
              ),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'رقم الفاتورة: $invoice',
                    style: const pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'الكاشير: $workerName',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
              pw.SizedBox(height: 3),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'التاريخ: $dateStr',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                  pw.Text(
                    'الوقت: $timeStr',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
              pw.SizedBox(height: 5),
              pw.Divider(
                height: 1,
                thickness: 0.5,
                color: PdfColors.grey500,
                borderStyle: pw.BorderStyle.dashed,
              ),
              pw.SizedBox(height: 3),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 4),
                decoration: const pw.BoxDecoration(
                  color: PdfColors.grey200,
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 4,
                      child: pw.Padding(
                        padding:
                        const pw.EdgeInsets.symmetric(horizontal: 3),
                        child: pw.Text(
                          'الصنف',
                          style: const pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'الكمية',
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'السعر',
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'الإجمالي',
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ...items.map((item) {
                final name = (item['product_name'] as String?)?.trim();
                final productName = (name != null && name.isNotEmpty)
                    ? name
                    : 'منتج #${item['product_id']}';

                final qty = (item['quantity'] as num?)?.toInt() ?? 0;
                final unitPrice =
                    (item['unit_price'] as num?)?.toDouble() ?? 0;
                final itemTotal =
                    (item['total_price'] as num?)?.toDouble() ?? 0;

                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 3),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(
                      bottom: pw.BorderSide(
                        color: PdfColors.grey400,
                        width: 0.3,
                      ),
                    ),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 4,
                        child: pw.Padding(
                          padding:
                          const pw.EdgeInsets.symmetric(horizontal: 3),
                          child: pw.Text(
                            productName,
                            style: const pw.TextStyle(fontSize: 8),
                            maxLines: 2,
                          ),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          '$qty',
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          unitPrice.toStringAsFixed(2),
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          itemTotal.toStringAsFixed(2),
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'عدد الأصناف:',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                  pw.Text(
                    '${items.length} مواد',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
              pw.SizedBox(height: 2),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'المجموع قبل الخصم والضريبة:',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                  pw.Text(
                    '${((sale['subtotal'] as num?) ?? total).toStringAsFixed(2)} ر.ي',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
              pw.SizedBox(height: 5),
              pw.Text('خصم: ${((sale['discount'] as num?) ?? 0).toStringAsFixed(2)} ر.ي', style: const pw.TextStyle(fontSize: 8)),
              pw.Text('ضريبة: ${((sale['tax_amount'] as num?) ?? 0).toStringAsFixed(2)} ر.ي', style: const pw.TextStyle(fontSize: 8)),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey300,
                  border: pw.Border.all(
                    color: PdfColors.black,
                    width: 1,
                  ),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'الإجمالي النهائي:',
                      style: const pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      '${total.toStringAsFixed(2)} ر.ي',
                      style: const pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'طريقة الدفع:',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                  pw.Text(
                    paymentMethod=='mixed' ? 'مختلط: نقد ${sale['cash_paid']} + محفظة ${sale['wallet_paid']}' : isCash
                        ? 'نقداً'
                        : 'محفظة${walletName != null ? ' ($walletName)' : ''}',
                    style: const pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Divider(
                height: 1,
                thickness: 0.5,
                color: PdfColors.grey500,
                borderStyle: pw.BorderStyle.dashed,
              ),
              pw.SizedBox(height: 5),
              pw.Center(
                child: pw.Column(
                  children: [
                    if (appearance.historicalUnknown) pw.Text('لم تحفظ إعدادات تصميم هذه الفاتورة تاريخيًا',style:const pw.TextStyle(fontSize:7)),
                    if (appearance.terms.isNotEmpty) pw.Text(appearance.terms,style:const pw.TextStyle(fontSize:7),textAlign:pw.TextAlign.center),
                    pw.Text(
                      appearance.footer,
                      style: const pw.TextStyle(
                        fontSize: 8,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.BarcodeWidget(
                      barcode: pw.Barcode.code128(),
                      data: invoice,
                      width: 160,
                      height: 35,
                      drawText: false,
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      invoice,
                      style: const pw.TextStyle(
                        fontSize: 7,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final sales = _visibleSales;

    return Scaffold(
      backgroundColor:
      colorScheme.surfaceContainerHighest.withValues(alpha: 0.22),
      appBar: AppBar(
        title: Text(
          _tr('مبيعاتي', 'My Sales'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: _tr('تحديث', 'Refresh'),
            onPressed: () => _loadSales(showLoader: false),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _isLoading
          ? const RetailStatus.loading()
          : FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: RefreshIndicator(
            onRefresh: refreshData,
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
                    child: _buildSearchBox(context),
                  ),
                ),
                if (sales.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(context),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      14,
                      2,
                      14,
                      18 + MediaQuery.of(context).padding.bottom,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          return _AnimatedSaleCard(
                            index: index,
                            child: _buildSaleCard(
                              context,
                              sales[index],
                            ),
                          );
                        },
                        childCount: sales.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final primary = colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            primary,
            primary.withValues(alpha: 0.78),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.20),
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
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.query_stats_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _tr('ملخص مبيعاتي', 'My Sales Summary'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            _tr('إجمالي مبيعاتي', 'My Total Sales'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: _totalSales),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return Text(
                _money(value),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_rounded,
                  color: Colors.white,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Text(
                  _tr('عدد الفواتير', 'Invoices'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Text(
                  '$_totalInvoices',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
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

  Widget _buildSearchBox(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.12),
        ),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() => _searchQuery = value);
        },
        decoration: InputDecoration(
          hintText: _tr(
            'ابحث برقم الفاتورة أو المحفظة...',
            'Search invoice or wallet...',
          ),
          hintStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: colorScheme.primary,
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

  Widget _buildSaleCard(
      BuildContext context,
      Map<String, dynamic> sale,
      ) {
    final colorScheme = Theme.of(context).colorScheme;
    final saleDate =
        DateTime.tryParse(sale['sale_date'] as String? ?? '') ?? DateTime.now();
    final paymentMethod = sale['payment_method'] as String? ?? 'cash';
    final isCash = paymentMethod == 'cash';
    final walletName = sale['wallet_name'] as String?;
    final saleId = sale['id'] as int? ?? 0;
    final isOpening = _openingSaleId == saleId;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isOpening ? null : () => _showSaleDetails(sale),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: colorScheme.primary,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sale['invoice_number'] as String? ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 13,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${_formatDate(saleDate)} • ${_formatTime(saleDate)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _money(sale['total_amount']),
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                Divider(
                  height: 1,
                  color: colorScheme.outline.withValues(alpha: 0.10),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildPaymentChip(
                      context,
                      isCash: isCash,
                      isMixed: paymentMethod == 'mixed',
                    ),
                    if (!isCash &&
                        walletName != null &&
                        walletName.trim().isNotEmpty) ...[
                      const SizedBox(width: 7),
                      Flexible(
                        child: _buildWalletChip(
                          context,
                          walletName,
                        ),
                      ),
                    ],
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: isOpening
                          ? SizedBox(
                        key: const ValueKey('loader'),
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.primary,
                        ),
                      )
                          : Container(
                        key: const ValueKey('arrow'),
                        width: 31,
                        height: 31,
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 13,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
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

  Widget _buildPaymentChip(
      BuildContext context, {
        required bool isCash,
        required bool isMixed,
      }) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = isCash ? colorScheme.primary : colorScheme.secondary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCash
                ? Icons.payments_outlined
                : Icons.account_balance_wallet_outlined,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            isMixed ? _tr('مختلط', 'Mixed') : isCash ? _tr('نقداً', 'Cash') : _tr('محفظة', 'Wallet'),
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletChip(
      BuildContext context,
      String walletName,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        walletName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final searching = _searchQuery.trim().isNotEmpty;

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
                searching
                    ? Icons.search_off_rounded
                    : Icons.receipt_long_rounded,
                size: 38,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              searching
                  ? _tr(
                'لا توجد نتائج مطابقة',
                'No matching results',
              )
                  : _tr(
                'لا توجد مبيعات حتى الآن',
                'No sales yet',
              ),
              style: TextStyle(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedSaleCard extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedSaleCard({
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(index),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: 280 + (index.clamp(0, 8).toInt() * 35),
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _SaleDetailsSheet extends StatelessWidget {
  final Map<String, dynamic> sale;
  final List<Map<String, dynamic>> saleItems;
  final UserModel user;
  final Future<void> Function() onPrint;

  const _SaleDetailsSheet({
    required this.sale,
    required this.saleItems,
    required this.user,
    required this.onPrint,
  });

  String _tr(BuildContext context, String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  String _money(BuildContext context, dynamic value) {
    final amount = (value as num?)?.toDouble() ?? 0;
    final formatted =
    amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2);
    return '$formatted ${_tr(context, 'ر.ي', 'YER')}';
  }

  String _formatDateTime(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}  '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final saleDate =
        DateTime.tryParse(sale['sale_date'] as String? ?? '') ?? DateTime.now();

    final paymentMethod = sale['payment_method'] as String? ?? 'cash';
    final isCash = paymentMethod == 'cash';
    final walletName = sale['wallet_name'] as String?;
    final walletNumber = sale['wallet_number'] as String?;
    final workerName =
        sale['worker_name'] as String? ?? user.fullName;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.86,
      minChildSize: 0.60,
      maxChildSize: 0.96,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 9),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outline.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    18,
                    16,
                    18,
                    20 + MediaQuery.of(context).padding.bottom,
                  ),
                  children: [
                    _buildHeader(context, saleDate),
                    const SizedBox(height: 18),
                    _buildInformationCard(
                      context,
                      workerName: workerName,
                      isCash: isCash,
                      isMixed: paymentMethod == 'mixed',
                      walletName: walletName,
                      walletNumber: walletNumber,
                    ),
                    const SizedBox(height: 18),
                    _buildProductsSection(context),
                    const SizedBox(height: 18),
                    _buildTotalCard(context),
                    const SizedBox(height: 16),
                    _buildPrintButton(context),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(
      BuildContext context,
      DateTime saleDate,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            Icons.receipt_long_rounded,
            color: colorScheme.primary,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _tr(context, 'تفاصيل الفاتورة', 'Invoice Details'),
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sale['invoice_number'] as String? ?? '',
                textDirection: TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _formatDateTime(saleDate),
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    );
  }

  Widget _buildInformationCard(
      BuildContext context, {
        required String workerName,
        required bool isCash,
        required bool isMixed,
        String? walletName,
        String? walletNumber,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.09),
        ),
      ),
      child: Column(
        children: [
          _infoRow(
            context,
            icon: Icons.person_outline_rounded,
            label: _tr(context, 'العامل', 'Worker'),
            value: workerName,
          ),
          const SizedBox(height: 13),
          _infoRow(
            context,
            icon: isCash
                ? Icons.payments_outlined
                : Icons.account_balance_wallet_outlined,
            label: _tr(context, 'طريقة الدفع', 'Payment Method'),
            value: isMixed ? _tr(context, 'مختلط', 'Mixed') : isCash
                ? _tr(context, 'نقداً', 'Cash')
                : _tr(context, 'محفظة', 'Wallet'),
          ),
          if (isMixed) ...[
            const SizedBox(height: 8),
            Text('Cash / نقد: ${sale['cash_paid']} • Wallet / محفظة: ${sale['wallet_paid']}'),
          ],
          if (!isCash &&
              walletName != null &&
              walletName.trim().isNotEmpty) ...[
            const SizedBox(height: 13),
            _infoRow(
              context,
              icon: Icons.wallet_outlined,
              label: _tr(context, 'المحفظة', 'Wallet'),
              value: walletName,
            ),
          ],
          if (!isCash &&
              walletNumber != null &&
              walletNumber.trim().isNotEmpty) ...[
            const SizedBox(height: 13),
            _infoRow(
              context,
              icon: Icons.numbers_rounded,
              label: _tr(context, 'رقم المحفظة', 'Wallet No.'),
              value: walletNumber,
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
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
            size: 17,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductsSection(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              _tr(context, 'المنتجات', 'Products'),
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                '${saleItems.length} ${_tr(context, 'صنف', 'items')}',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...saleItems.map(
              (item) => _buildProductItem(context, item),
        ),
      ],
    );
  }

  Widget _buildProductItem(
      BuildContext context,
      Map<String, dynamic> item,
      ) {
    final colorScheme = Theme.of(context).colorScheme;
    final name = (item['product_name'] as String?)?.trim();
    final productName = (name != null && name.isNotEmpty)
        ? name
        : '${_tr(context, 'منتج', 'Product')} #${item['product_id']}';

    final sku = (item['product_sku'] as String?)?.trim();
    final barcode = (item['product_barcode'] as String?)?.trim();

    final qty = (item['quantity'] as num?)?.toInt() ?? 0;
    final unitPrice = (item['unit_price'] as num?)?.toDouble() ?? 0;
    final total = (item['total_price'] as num?)?.toDouble() ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.11),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              size: 21,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if ((sku != null && sku.isNotEmpty) ||
                    (barcode != null && barcode.isNotEmpty)) ...[
                  const SizedBox(height: 3),
                  Text(
                    [
                      if (sku != null && sku.isNotEmpty) 'SKU: $sku',
                      if (barcode != null && barcode.isNotEmpty)
                        '${_tr(context, 'باركود', 'Barcode')}: $barcode',
                    ].join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 9,
                    ),
                  ),
                ],
                const SizedBox(height: 5),
                Text(
                  '$qty × ${_money(context, unitPrice)}',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _money(context, total),
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final total = (sale['total_amount'] as num?)?.toDouble() ?? 0;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.13),
        ),
      ),
      child: Row(
        children: [
          Text(
            _tr(context, 'الإجمالي النهائي', 'Grand Total'),
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),
          Text(
            _money(context, total),
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrintButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 52,
      child: ElevatedButton.icon(
        onPressed: () async {
          await onPrint();
        },
        icon: const Icon(Icons.print_rounded),
        label: Text(
          _tr(context, 'طباعة الفاتورة', 'Print Invoice'),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
