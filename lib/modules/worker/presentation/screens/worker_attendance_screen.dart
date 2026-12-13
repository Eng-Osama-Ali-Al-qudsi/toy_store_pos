import 'package:flutter/material.dart';
import '../../../../core/theme/retail_design.dart';
import '../../../../core/database/database_helper.dart';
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
  final repo = AttendanceRepository(DatabaseHelper.instance);
  List<AttendanceModel> history = [];
  bool busy = true;
  String? error;
  int days = 7;
  AttendanceModel? get openSession {
    for (final item in history) {if (item.checkOutTime == null) return item;}
    return null;
  }
  @override
  void initState() {super.initState(); load();}
  String tr(String ar, String en) => RetailDesign.tr(context, ar, en);
  Future<void> load() async {
    if (!mounted) return;
    setState(() {busy = true; error = null;});
    try {
      final rows = await repo.getAttendanceByUser(widget.user.id!);
      if (mounted) setState(() => history = rows);
    } catch (e) {if (mounted) setState(() => error = '$e');}
    finally {if (mounted) setState(() => busy = false);}
  }
  Future<void> changeSession() async {
    if (busy) return;
    final session = openSession;
    setState(() {busy = true; error = null;});
    try {
      if (session != null) {
        final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
          title: Text(tr('إنهاء جلسة العمل', 'End work session')),
          content: Text(tr('يمكنك بدء جلسة جديدة اليوم. لن يتم تسجيل خروجك من حساب التطبيق.', 'You can start another shift today. Your app account will stay signed in.')),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('إلغاء', 'Cancel'))), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('إنهاء', 'End')))],
        ));
        if (!mounted || confirmed != true) return;
      }
      final result = session == null ? await repo.checkIn(widget.user.id!) : await repo.checkOut(session.id!);
      if (!mounted) return;
      if (result <= 0) throw StateError(tr('تعذر تسجيل الجلسة؛ حدّث البيانات', 'Unable to record session; refresh data'));
      await load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(session == null ? tr('تم بدء جلسة العمل', 'Work session started') : tr('تم إنهاء جلسة العمل', 'Work session ended'))));
    } catch (e) {if (mounted) setState(() => error = '$e');}
    finally {if (mounted) setState(() => busy = false);}
  }
  String time(DateTime value) => MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(value));
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), scheme = theme.colorScheme;
    final now = DateTime.now(), today = AttendanceRepository.day(DateTime.now());
    final todays = history.where((a) => a.date == today).toList();
    final hours = todays.fold<double>(0, (sum, item) => sum + (item.workHours ?? 0));
    final active = openSession;
    final start = DateTime(now.year, now.month, now.day - days + 1);
    final records = history.where((a) => a.checkOutTime == null || !a.checkInTime.isBefore(start));
    return Scaffold(appBar: AppBar(title: Text(tr('الحضور والانصراف', 'Attendance')), actions: [IconButton(tooltip: tr('تحديث', 'Refresh'), onPressed: busy ? null : load, icon: const Icon(Icons.refresh))]),
      body: RetailList(children: [
        Card(color: scheme.primary, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [CircleAvatar(backgroundColor: scheme.onPrimary, child: Icon(Icons.person_outline, color: scheme.primary)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.user.fullName, style: theme.textTheme.titleLarge?.copyWith(color: scheme.onPrimary)), Text(tr('موظف • جلسة عمل يدوية', 'Employee • manual work session'), style: TextStyle(color: scheme.onPrimary))]))]),
          const SizedBox(height: 16), Text(active == null ? tr('غير مسجل في جلسة عمل', 'Not working') : tr('جلسة عمل مفتوحة', 'Work session open'), style: TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.bold)),
          if (active != null) Text('${tr('بداية الجلسة', 'Started')}: ${active.date} • ${time(active.checkInTime)}', style: TextStyle(color: scheme.onPrimary)),
        ]))),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Wrap(spacing: 24, runSpacing: 12, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tr('جلسات اليوم', 'Sessions today')), Text('${todays.length}', style: theme.textTheme.headlineSmall)]),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tr('الساعات المسجلة اليوم', 'Closed hours today')), Text(hours.toStringAsFixed(2), style: theme.textTheme.headlineSmall)]),
        ]))),
        if (busy) const LinearProgressIndicator(),
        if (error != null) Padding(padding: const EdgeInsets.all(12), child: Text(error!, style: TextStyle(color: scheme.error))),
        FilledButton.icon(onPressed: busy ? null : changeSession, icon: Icon(active == null ? Icons.login : Icons.logout), label: Text(active == null ? tr('بدء جلسة عمل', 'Start work session') : tr('إنهاء جلسة العمل', 'End work session'))),
        Text(tr('جلسة العمل منفصلة عن تسجيل الدخول؛ إغلاق التطبيق لا يسجل الانصراف.', 'Work sessions are separate from sign-in. Closing the app does not clock out.')),
        const SizedBox(height: 16), Text(tr('سجل جلسات العمل', 'Work session history'), style: theme.textTheme.titleLarge),
        Wrap(spacing: 8, children: [for (final d in [1, 7, 30, 365]) ChoiceChip(label: Text(d == 1 ? tr('اليوم', 'Today') : '$d ${tr('يوم', 'days')}'), selected: d == days, onSelected: (selected) {if (selected) setState(() => days = d);})]),
        if (records.isEmpty && !busy) Padding(padding: const EdgeInsets.all(12), child: Text(tr('لا توجد سجلات في هذه الفترة', 'No records in this period'))),
        for (final item in records) Card(child: ListTile(leading: Icon(item.checkOutTime == null ? Icons.access_time : Icons.check_circle_outline, color: RetailDesign.readableOn(scheme.primary, scheme.surface)), title: Text(item.date), subtitle: Text('${time(item.checkInTime)} — ${item.checkOutTime == null ? tr('مفتوحة', 'Open') : time(item.checkOutTime!)}'), trailing: item.workHours == null ? null : Text('${item.workHours!.toStringAsFixed(2)} ${tr('ساعة', 'h')}'))),
      ]));
  }
}
