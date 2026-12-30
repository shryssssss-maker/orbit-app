import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../motion/pressable.dart';
import '../theme/orbit_theme.dart';
import '../widgets/art.dart';
import '../widgets/controls.dart';
import '../widgets/event_tiles.dart';
import 'plans_page.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen>
    with SingleTickerProviderStateMixin {
  static const _past = 60;
  static const _span = 420;
  static const _rowHeight = 48.0;

  late final DateTime _today = dayOf(ref.read(nowProvider));
  late DateTime _day = _today;
  late final _pages = PageController(initialPage: _past);

  /// 0 shows one week, 1 shows the whole month.
  late final _month = AnimationController(vsync: this);
  Interest? _interest;
  bool _freeOnly = false;

  @override
  void dispose() {
    _pages.dispose();
    _month.dispose();
    super.dispose();
  }

  void _goTo(DateTime day) {
    final page = _past + daysBetween(_today, day);
    if (page < 0 || page >= _span) return;
    final near = (page - (_pages.page ?? page)).abs() <= 1;
    setState(() => _day = day);
    if (near) {
      _pages.animateToPage(page,
        duration: const Duration(milliseconds: 380), curve: Curves.easeOutQuint);
    } else {
      _pages.jumpToPage(page);
    }
  }

  void _springMonth(double target, [double velocity = 0]) {
    if (target != _month.value.roundToDouble()) HapticFeedback.selectionClick();
    _month.animateWith(SpringSimulation(
      SpringDescription.withDurationAndBounce(duration: const Duration(milliseconds: 420)),
      _month.value, target, velocity, snapToEnd: true));
  }

  bool _matches(OrbitEvent e) =>
      (_interest == null || e.interest == _interest) && (!_freeOnly || e.isFree);

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(eventsProvider);
    final events = all.where(_matches).toList();
    final top = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        SizedBox(height: top + 8),
        _Header(
          onToday: () {
            _goTo(_today);
            _springMonth(0);
          },
        ),
        const SizedBox(height: 20),
        _MonthStrip(
          day: _day,
          events: all,
          expansion: _month,
          rowHeight: _rowHeight,
          onPick: _goTo,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ClipRSuperellipse(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(OrbitRadius.panel)),
            child: ColoredBox(
              color: OrbitColors.surface,
              child: Column(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _springMonth(_month.value > 0.5 ? 0 : 1),
                    onVerticalDragStart: (_) => _month.stop(),
                    onVerticalDragUpdate: (d) =>
                        _month.value += d.delta.dy / (_rowHeight * 5),
                    onVerticalDragEnd: (d) {
                      final v = (d.primaryVelocity ?? 0) / (_rowHeight * 5);
                      _springMonth(_month.value + v * 0.15 > 0.5 ? 1 : 0, v);
                    },
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        Semantics(
                          button: true,
                          label: 'Show month',
                          child: Container(
                            width: 40, height: 4,
                            decoration: const ShapeDecoration(
                              color: OrbitColors.grabber, shape: StadiumBorder()),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _DayTitle(day: _day, onStep: (n) => _goTo(addDays(_day, n))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _filters(all),
                  Expanded(
                    child: PageView.builder(
                      controller: _pages,
                      itemCount: _span,
                      onPageChanged: (p) {
                        final day = addDays(_today, p - _past);
                        if (day != _day) {
                          HapticFeedback.selectionClick();
                          setState(() => _day = day);
                        }
                      },
                      itemBuilder: (context, p) =>
                          _dayList(addDays(_today, p - _past), events),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _filters(List<OrbitEvent> all) {
    final upcoming = all.where((e) => daysBetween(_today, e.start) >= 0);
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: OrbitSpace.edge),
        children: [
          OrbitChip(
            label: 'Free',
            icon: LucideIcons.ticket,
            selected: _freeOnly,
            onTap: () => setState(() => _freeOnly = !_freeOnly),
          ),
          for (final i in Interest.values) ...[
            const SizedBox(width: 6),
            OrbitChip(
              label: i.label,
              icon: i.icon,
              iconColor: i.color,
              count: upcoming.where((e) => e.interest == i).length,
              selected: _interest == i,
              onTap: () => setState(() => _interest = _interest == i ? null : i),
            ),
          ],
        ],
      ),
    );
  }

  Widget _dayList(DateTime day, List<OrbitEvent> events) {
    final here = events.where((e) => dayOf(e.start) == day).toList();
    if (here.isEmpty) {
      final next = events.where((e) => dayOf(e.start).isAfter(day)).firstOrNull;
      return ListView(
        padding: EdgeInsets.zero,
        children: [
          EmptyNote(
            title: 'Nothing on this day',
            action: next == null ? null : 'Next: ${DateFormat('EEE d MMM').format(next.start)}',
            onAction: next == null ? null : () => _goTo(dayOf(next.start)),
          ),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 12, bottom: 28),
      itemCount: here.length,
      itemBuilder: (context, i) => EventRow(
        here[i],
        key: ValueKey(here[i].id),
        showDay: MediaQuery.sizeOf(context).width >= 390,
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onToday});
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: OrbitSpace.edge),
    child: Row(
      children: [
        const PlaceTile(size: 40),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MUJ', style: OrbitText.row.copyWith(fontSize: 16, height: 1.2)),
              const SizedBox(height: 1),
              Text('Jaipur, RJ', style: OrbitText.meta),
            ],
          ),
        ),
        RoundIcon(icon: LucideIcons.calendarDays, label: 'Go to today', onTap: onToday),
        const SizedBox(width: 8),
        Pressable(
          label: 'Your plans',
          scale: 0.9,
          onTap: () => openPlans(context),
          child: Container(
            width: 40, height: 40,
            decoration: ShapeDecoration(color: OrbitColors.fill, shape: squircle(15)),
            padding: const EdgeInsets.all(3),
            child: Image.asset('assets/images/orbit_logo.png', cacheWidth: 160),
          ),
        ),
      ],
    ),
  );
}

class _DayTitle extends StatelessWidget {
  const _DayTitle({required this.day, required this.onStep});
  final DateTime day;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Row(
      children: [
        _arrow(LucideIcons.chevronLeft, 'Previous day', -1),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: FittedBox(
              key: ValueKey(day),
              fit: BoxFit.scaleDown,
              child: Text(longDate(day), maxLines: 1, style: OrbitText.heading),
            ),
          ),
        ),
        _arrow(LucideIcons.chevronRight, 'Next day', 1),
      ],
    ),
  );

  Widget _arrow(IconData icon, String label, int step) => Pressable(
    label: label,
    scale: 0.85,
    onTap: () => onStep(step),
    child: SizedBox(
      width: 46, height: 40,
      child: Icon(icon, size: 24, color: OrbitColors.ink),
    ),
  );
}
