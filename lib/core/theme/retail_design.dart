import 'package:flutter/material.dart';

/// Shared spacing and safe content widths for redesigned workspaces.
class RetailDesign {
  static const gap = 12.0;
  /// Scale only concrete sizes; null sizes inherit naturally. System TextScaler remains intact.
  static TextStyle? scaleStyle(TextStyle? style, double factor, String? family) {
    if (style == null) return null;
    final size = style.fontSize;
    return style.copyWith(fontFamily: family, fontSize: size == null ? null : size * factor);
  }
  static TextTheme scaleTheme(TextTheme theme, double factor, String? family) => TextTheme(
    displayLarge: scaleStyle(theme.displayLarge, factor, family),
    displayMedium: scaleStyle(theme.displayMedium, factor, family),
    displaySmall: scaleStyle(theme.displaySmall, factor, family),
    headlineLarge: scaleStyle(theme.headlineLarge, factor, family),
    headlineMedium: scaleStyle(theme.headlineMedium, factor, family),
    headlineSmall: scaleStyle(theme.headlineSmall, factor, family),
    titleLarge: scaleStyle(theme.titleLarge, factor, family),
    titleMedium: scaleStyle(theme.titleMedium, factor, family),
    titleSmall: scaleStyle(theme.titleSmall, factor, family),
    bodyLarge: scaleStyle(theme.bodyLarge, factor, family),
    bodyMedium: scaleStyle(theme.bodyMedium, factor, family),
    bodySmall: scaleStyle(theme.bodySmall, factor, family),
    labelLarge: scaleStyle(theme.labelLarge, factor, family),
    labelMedium: scaleStyle(theme.labelMedium, factor, family),
    labelSmall: scaleStyle(theme.labelSmall, factor, family),
  );
  static Color selectionSurface(Color surface, Color accent) => Color.alphaBlend(accent.withValues(alpha: .14), surface);
  static ChipThemeData chips(Color surface, Color accent, String? family, double scale, double radius) {
    final selected = selectionSurface(surface, accent);
    final plainInk = inkOn(surface);
    final selectedInk = inkOn(selected);
    return ChipThemeData(
      color: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.disabled) ? Color.alphaBlend(plainInk.withValues(alpha:.07),surface) : states.contains(WidgetState.selected) ? selected : surface),
      backgroundColor: surface,
      selectedColor: selected,
      secondarySelectedColor: selected,
      disabledColor: Color.alphaBlend(plainInk.withValues(alpha: .07), surface),
      labelStyle: TextStyle(color: plainInk, fontFamily: family, fontSize: 12 * scale, fontWeight: FontWeight.w600),
      secondaryLabelStyle: TextStyle(color: selectedInk, fontFamily: family, fontSize: 12 * scale, fontWeight: FontWeight.w700),
      checkmarkColor: selectedInk,
      iconTheme: IconThemeData(color: plainInk),
      side: BorderSide(color: readableOn(accent, surface)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
    );
  }
  static SegmentedButtonThemeData segments(Color surface, Color accent) => SegmentedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? selectionSurface(surface, accent) : surface),
      foregroundColor: WidgetStateProperty.resolveWith((states) => inkOn(states.contains(WidgetState.selected) ? selectionSurface(surface, accent) : surface)),
      side: WidgetStatePropertyAll(BorderSide(color: readableOn(accent, surface))),
      minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
    ),
  );
  static Duration motion(BuildContext context) => MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180);

  static double contrast(Color a, Color b) {
    final x = a.computeLuminance(), y = b.computeLuminance();
    return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
  }
  static Color inkOn(Color background) => contrast(Colors.black, background) >= contrast(Colors.white, background) ? Colors.black : Colors.white;
  static Color readableOn(Color desired, Color background) {
    if (contrast(desired, background) >= 4.5) return desired;
    final target = inkOn(background);
    for (var step = 1; step <= 20; step++) {
      final candidate = Color.lerp(desired, target, step / 20)!;
      if (contrast(candidate, background) >= 4.5) return candidate;
    }
    return target;
  }
  static String tr(BuildContext context, String ar, String en) => Localizations.localeOf(context).languageCode == 'ar' ? ar : en;
  static const pagePadding = 16.0;
  static const maxContentWidth = 1100.0;
  static const minTouchTarget = 48.0;
  static int gridColumns(double width,{double minWidth=160,int maxColumns=4}) => ((width+gap)/(minWidth+gap)).floor().clamp(1,maxColumns).toInt();
}
class RetailWorkspace extends StatelessWidget {
  final Widget child;
  const RetailWorkspace({super.key,required this.child});
  @override
  Widget build(BuildContext context) => Align(alignment:Alignment.topCenter,child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:RetailDesign.maxContentWidth),child:child));
}

/// Responsive navigation preserving a single tab body across width changes.
class RetailShell extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelected;
  final List<NavigationDestination> destinations;
  final Widget body;
  const RetailShell({super.key, required this.index, required this.onSelected, required this.destinations, required this.body});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 800 && size.height >= 480;
    return Scaffold(
      body: Row(children: [
        if (wide) SafeArea(child: NavigationRail(
          selectedIndex: index,
          onDestinationSelected: onSelected,
          labelType: NavigationRailLabelType.all,
          destinations: [for (final d in destinations) NavigationRailDestination(icon: d.icon, selectedIcon: d.selectedIcon, label: Text(d.label))],
        )),
        if (wide) const VerticalDivider(width: 1),
        Expanded(key: const ValueKey('retail_shell_body'), child: body),
      ]),
      bottomNavigationBar: wide ? null : NavigationBar(animationDuration: RetailDesign.motion(context), selectedIndex: index, onDestinationSelected: onSelected, destinations: destinations),
    );
  }
}

/// Bounded, accessible status panel used by list and report screens.
class RetailStatus extends StatelessWidget {
  final String? message;
  final bool loading, error;
  const RetailStatus.loading({super.key}) : message = null, loading = true, error = false;
  const RetailStatus.empty({super.key, this.message}) : loading = false, error = false;
  const RetailStatus.error({super.key, required this.message}) : loading = false, error = true;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final title = loading ? RetailDesign.tr(context, 'جاري التحميل', 'Loading') : error ? RetailDesign.tr(context, 'تعذر عرض البيانات', 'Unable to display data') : RetailDesign.tr(context, 'لا توجد بيانات', 'No data');
    return Center(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, children: [
      if (loading) const CircularProgressIndicator() else Icon(error ? Icons.error_outline : Icons.inbox_outlined, size: 32, color: error ? scheme.error : scheme.onSurfaceVariant),
      const SizedBox(height: 12),
      Semantics(liveRegion: true, child: Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium)),
      if (message != null) ...[const SizedBox(height: 8), SelectableText(message!, textAlign: TextAlign.center)],
    ]))))));
  }
}

/// Forms stay comfortably readable on tablets while preserving normal phone scrolling.
class RetailFormScroll extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final Widget child;
  const RetailFormScroll({super.key, this.padding = const EdgeInsets.all(16), required this.child});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: padding,
    child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760),
      child: SizedBox(width: double.infinity, child: child))));
}

class RetailList extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final List<Widget> children;
  final ScrollPhysics? physics;
  const RetailList({super.key, this.padding = const EdgeInsets.all(16), this.physics, required this.children});
  @override
  Widget build(BuildContext context) => RetailWorkspace(child: ListView(padding: padding, physics: physics, children: children));
}

/// Translated static action labels; user-entered values never pass through this.
class RetailLabel extends StatelessWidget {
  final String ar, en;
  const RetailLabel(this.ar, this.en, {super.key});
  @override
  Widget build(BuildContext context) => Text(RetailDesign.tr(context, ar, en));
}


class RetailTrend extends StatelessWidget {
  final List<double> values;
  final String label;
  const RetailTrend({super.key,required this.values,required this.label});
  @override
  Widget build(BuildContext context) {
    final scheme=Theme.of(context).colorScheme;
    return Semantics(label:label, child:SizedBox(height:120,width:double.infinity,child:CustomPaint(painter:_RetailTrendPainter(values, RetailDesign.readableOn(scheme.primary,scheme.surface),scheme.outlineVariant))));
  }
}
class _RetailTrendPainter extends CustomPainter {
  final List<double> values;
  final Color ink,grid;
  const _RetailTrendPainter(this.values,this.ink,this.grid);
  @override
  void paint(Canvas canvas,Size size) {
    if(values.isEmpty||size.width<=16||size.height<=16)return;
    double low=0,high=0;
    for(final v in values){if(v<low)low=v;if(v>high)high=v;}
    if(high==low)high=low+1;
    double y(double v)=>8+(high-v)/(high-low)*(size.height-16);
    final baseline=y(0);
    canvas.drawLine(Offset(8,baseline),Offset(size.width-8,baseline),Paint()..color=grid..strokeWidth=1);
    final points=[for(var i=0;i<values.length;i++)Offset(values.length==1?size.width/2:8+i*(size.width-16)/(values.length-1),y(values[i]))];
    final line=Path()..moveTo(points.first.dx,points.first.dy);
    for(final p in points.skip(1)){line.lineTo(p.dx,p.dy);}
    if(points.length>1){
      final area=Path.from(line)..lineTo(points.last.dx,baseline)..lineTo(points.first.dx,baseline)..close();
      canvas.drawPath(area,Paint()..color=ink.withValues(alpha:.12));
      canvas.drawPath(line,Paint()..color=ink..strokeWidth=2.5..style=PaintingStyle.stroke..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round);
    }
    canvas.drawCircle(points.last,4,Paint()..color=ink);
  }
  @override bool shouldRepaint(covariant _RetailTrendPainter oldDelegate)=>oldDelegate.values!=values||oldDelegate.ink!=ink||oldDelegate.grid!=grid;
}

class RetailMetricBanner extends StatelessWidget {
  final String label,value;
  final IconData icon;
  const RetailMetricBanner({super.key,required this.label,required this.value,required this.icon});
  @override Widget build(BuildContext context){
    final theme=Theme.of(context),scheme=theme.colorScheme;
    final background=scheme.primary,ink=RetailDesign.inkOn(background);
    return Card(color:background,child:Padding(padding:const EdgeInsets.all(16),child:Row(children:[
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:theme.textTheme.bodyMedium?.copyWith(color:ink)),const SizedBox(height:6),Text(value,style:theme.textTheme.headlineSmall?.copyWith(color:ink,fontWeight:FontWeight.w700))])),
      const SizedBox(width:12),Icon(icon,color:ink,size:32),
    ])));
  }
}
