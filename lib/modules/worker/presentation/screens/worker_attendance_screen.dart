import 'package:flutter/material.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../manager/data/models/user_model.dart';
import '../../../manager/data/models/attendance_model.dart';
import '../../../manager/data/repositories/attendance_repository.dart';

class WorkerAttendanceScreen extends StatefulWidget {
  final UserModel user;

  const WorkerAttendanceScreen({super.key, required this.user});

  @override
  State<WorkerAttendanceScreen> createState() => _WorkerAttendanceScreenState();
}

class _WorkerAttendanceScreenState extends State<WorkerAttendanceScreen> {
  final AttendanceRepository _attendanceRepository = AttendanceRepository(DatabaseHelper.instance);

  AttendanceModel? _todayAttendance;
  List<AttendanceModel> _history = [];
  bool _isLoading = true;

  // ✅ حالات جديدة
  bool get _hasCheckedIn => _todayAttendance != null;
  bool get _hasCheckedOut => _todayAttendance?.checkOutTime != null;
  bool get _canCheckIn => !_hasCheckedIn;
  bool get _canCheckOut => _hasCheckedIn && !_hasCheckedOut;

  @override
  void initState() {
    super.initState();
    _loadAttendance();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  Future<void> _loadAttendance() async {
    setState(() => _isLoading = true);
    final today = await _attendanceRepository.getTodayAttendance(widget.user.id!);
    final history = await _attendanceRepository.getAttendanceByUser(widget.user.id!);

    if (mounted) {
      setState(() {
        _todayAttendance = today;
        _history = history;
        _isLoading = false;
      });
    }
  }

  // ✅ تسجيل الحضور - بدون تأكيد (يعمل مباشرة)
  Future<void> _checkIn() async {
    if (!_canCheckIn) {
      _showMessage(_tr('أنت مسجل حضور بالفعل اليوم', 'You are already checked in today'), false);
      return;
    }

    final result = await _attendanceRepository.checkIn(widget.user.id!);
    if (result > 0) {
      await _loadAttendance();
      _showMessage(_tr('تم تسجيل الحضور بنجاح', 'Checked in successfully'), true);
    } else if (result == -2) {
      _showMessage(_tr('أنت مسجل حضور بالفعل اليوم', 'You are already checked in today'), false);
    } else {
      _showMessage(_tr('فشل تسجيل الحضور', 'Failed to check in'), false);
    }
  }

  // ✅ تسجيل الانصراف - مع تأكيد قوي
  Future<void> _checkOut() async {
    if (!_canCheckOut) {
      _showMessage(_tr('لا يمكن تسجيل الانصراف', 'Cannot check out'), false);
      return;
    }

    // ✅ نافذة تأكيد
    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF44336).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFF44336), size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _tr('تأكيد تسجيل الانصراف', 'Confirm Check Out'),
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
                'هل أنت متأكد من تسجيل الانصراف؟',
                'Are you sure you want to check out?',
              ),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFF9800)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline, color: Color(0xFFFF9800), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _tr('تنبيه هام', 'Important Notice'),
                          style: const TextStyle(
                            color: Color(0xFFE65100),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _tr(
                      '• بعد تسجيل الانصراف لن تتمكن من تسجيل الدخول مرة أخرى هذا اليوم.\n• سيتم إغلاق جلستك الحالية.\n• جميع البيانات محفوظة تلقائياً.',
                      '• After checking out, you cannot check in again today.\n• Your session will be closed.\n• All data is saved automatically.',
                    ),
                    style: const TextStyle(fontSize: 12, color: Color(0xFFE65100), height: 1.6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _tr('هل ما زلت تريد تسجيل الانصراف؟', 'Do you still want to check out?'),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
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
            icon: const Icon(Icons.logout, size: 18),
            label: Text(_tr('تسجيل الانصراف', 'Check Out')),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF44336),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final result = await _attendanceRepository.checkOut(_todayAttendance!.id!);
    if (result > 0) {
      await _loadAttendance();
      _showMessage(_tr('تم تسجيل الانصراف بنجاح', 'Checked out successfully'), true);
    } else {
      _showMessage(_tr('فشل تسجيل الانصراف', 'Failed to check out'), false);
    }
  }

  void _showMessage(String message, bool isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? const Color(0xFF4CAF50) : const Color(0xFFF44336),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_tr('الحضور والانصراف', 'Attendance'))),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildStatusCard(context),
            const SizedBox(height: 24),
            Text(
              _tr('سجل الحضور', 'Attendance History'),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            if (_history.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    _tr('لا توجد سجلات حضور', 'No attendance records'),
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ),
              )
            else
              ..._history.take(10).map((a) => _buildAttendanceCard(context, a)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    // تحديد الألوان والحالة
    Color gradientStart;
    Color gradientEnd;
    IconData icon;
    String statusText;
    String subText;
    Color buttonColor;
    String buttonText;
    VoidCallback? onButtonPressed;
    bool buttonEnabled = true;

    if (!_hasCheckedIn) {
      // لم يسجل حضور
      gradientStart = const Color(0xFF2196F3);
      gradientEnd = const Color(0xFF1976D2);
      icon = Icons.login;
      statusText = _tr('غير مسجل', 'Not Checked In');
      subText = _tr('سجل حضورك لبدء يوم العمل', 'Check in to start your day');
      buttonColor = Colors.white;
      buttonText = _tr('تسجيل الحضور', 'Check In');
      onButtonPressed = _checkIn;
    } else if (!_hasCheckedOut) {
      // مسجل حضور - لم ينصرف
      gradientStart = const Color(0xFF4CAF50);
      gradientEnd = const Color(0xFF388E3C);
      icon = Icons.access_time;
      statusText = _tr('مسجل حضور', 'Checked In');
      subText = '${_tr('وقت الحضور', 'Check In')}: ${_todayAttendance!.checkInTime.hour}:${_todayAttendance!.checkInTime.minute.toString().padLeft(2, '0')}';
      buttonColor = Colors.white;
      buttonText = _tr('تسجيل الانصراف', 'Check Out');
      onButtonPressed = _checkOut;
    } else {
      // انصرف
      gradientStart = const Color(0xFF9E9E9E);
      gradientEnd = const Color(0xFF616161);
      icon = Icons.check_circle;
      statusText = _tr('تم تسجيل الانصراف', 'Checked Out');
      subText = '${_tr('ساعات العمل', 'Work Hours')}: ${_todayAttendance!.workHours?.toStringAsFixed(1) ?? 0} ${_tr('ساعة', 'hrs')}';
      buttonColor = Colors.white;
      buttonText = _tr('انتهى يوم العمل', 'Day Ended');
      onButtonPressed = null;
      buttonEnabled = false;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [gradientStart, gradientEnd],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 64),
          const SizedBox(height: 16),
          Text(
            statusText,
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            DateTime.now().toString().substring(0, 10),
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            subText,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 15),
          ),
          const SizedBox(height: 24),
          // ✅ زر يعطّل بعد الانصراف
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: buttonEnabled ? onButtonPressed : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                foregroundColor: _hasCheckedOut ? Colors.grey : gradientStart,
                disabledBackgroundColor: Colors.white.withValues(alpha: 0.3),
                disabledForegroundColor: Colors.white.withValues(alpha: 0.5),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                buttonText,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (_hasCheckedOut) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.info_outline, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    _tr('لا يمكن تسجيل حضور آخر اليوم', 'Cannot check in again today'),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAttendanceCard(BuildContext context, AttendanceModel attendance) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasCheckOut = attendance.checkOutTime != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: (hasCheckOut ? const Color(0xFF4CAF50) : const Color(0xFF2196F3)).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            hasCheckOut ? Icons.check_circle : Icons.access_time,
            color: hasCheckOut ? const Color(0xFF4CAF50) : const Color(0xFF2196F3),
          ),
        ),
        title: Text(
          attendance.date,
          style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${_tr('حضور', 'In')}: ${attendance.checkInTime.hour}:${attendance.checkInTime.minute.toString().padLeft(2, '0')}'),
            if (hasCheckOut)
              Text('${_tr('انصراف', 'Out')}: ${attendance.checkOutTime!.hour}:${attendance.checkOutTime!.minute.toString().padLeft(2, '0')}'),
            if (attendance.workHours != null && attendance.workHours! > 0)
              Text(
                '${_tr('ساعات', 'Hours')}: ${attendance.workHours!.toStringAsFixed(1)}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4CAF50)),
              ),
          ],
        ),
      ),
    );
  }
}