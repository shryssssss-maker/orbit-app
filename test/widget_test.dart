import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orbit/data/models.dart';
import 'package:orbit/data/providers.dart';
import 'package:orbit/main.dart';
import 'package:orbit/motion/card_flight.dart';
import 'package:orbit/screens/event_page.dart';

final _now = DateTime(2026, 11, 10, 9);

Future<void> _start(WidgetTester tester, {Size size = const Size(393, 852)}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [nowProvider.overrideWithValue(_now)],
    child: const OrbitApp(opening: false),
  ));
  await tester.pumpAndSettle();
}

void main() {
  test('date labels', () {
    expect(longDate(DateTime(2026, 11, 10)), 'Tuesday, November 10th');
    expect(longDate(DateTime(2026, 11, 11)), 'Wednesday, November 11th');
    expect(longDate(DateTime(2026, 11, 22)), 'Sunday, November 22nd');
    expect(dayLabel(DateTime(2026, 11, 10, 20), _now), 'Tonight');
    expect(dayLabel(DateTime(2026, 11, 11, 8), _now), 'Tomorrow');
    expect(timeLabel(DateTime(2026, 1, 1, 12)), '12 PM');
    expect(timeLabel(DateTime(2026, 1, 1, 18, 30)), '6:30 PM');
  });

  testWidgets('a card opens into its page and back closes it', (tester) async {
    await _start(tester);
    expect(find.text('Tuesday, November 10th'), findsOneWidget);

    await tester.tap(find.text('Coffee Cupping 101'));
    await tester.pumpAndSettle();
    expect(find.byType(EventPage), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(EventPage), findsNothing);
    expect(find.text('Coffee Cupping 101'), findsOneWidget);
  });

  testWidgets('back in the middle of opening reverses without a jump', (tester) async {
    await _start(tester);
    await tester.tap(find.text('Coffee Cupping 101'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final route = ModalRoute.of(tester.element(find.byType(EventPage)))!;
    final before = route.animation!.value;
    expect(before, inExclusiveRange(0.05, 0.98));

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect((route.animation!.value - before).abs(), lessThan(0.15));
    await tester.pumpAndSettle();
    expect(find.byType(EventPage), findsNothing);
  });

  testWidgets('pulling the page down closes it, a small pull does not', (tester) async {
    await _start(tester);
    await tester.tap(find.text('Coffee Cupping 101'));
    await tester.pumpAndSettle();

    await tester.timedDragFrom(
      const Offset(200, 420), const Offset(0, 60), const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.byType(EventPage), findsOneWidget);
    final page = tester.getTopLeft(find.byType(EventPage));
    expect(page.dx.abs() + page.dy.abs(), lessThan(0.5));

    await tester.timedDragFrom(
      const Offset(200, 420), const Offset(0, 260), const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.byType(EventPage), findsNothing);
  });

  testWidgets('the card is hidden while its page is open', (tester) async {
    await _start(tester);
    await tester.tap(find.text('Coffee Cupping 101'));
    await tester.pumpAndSettle();
    final hidden = tester.widgetList<Opacity>(find.descendant(
      of: find.byType(CardSource, skipOffstage: false).first,
      matching: find.byType(Opacity, skipOffstage: false)));
    expect(hidden.first.opacity, 0);
  });

  testWidgets('interest is remembered in Your plans', (tester) async {
    await _start(tester);
    await tester.tap(find.text('Coffee Cupping 101'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Interested'));
    await tester.pumpAndSettle();
    expect(find.text("You're interested"), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Your plans'));
    await tester.pumpAndSettle();
    expect(find.text('Coffee Cupping 101'), findsOneWidget);
  });

  testWidgets('month opens, a day can be picked, tabs and search work', (tester) async {
    await _start(tester);
    await tester.tap(find.bySemanticsLabel('Show month'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Tuesday 17 November'));
    await tester.pumpAndSettle();
    expect(find.text('Tuesday, November 17th'), findsOneWidget);
    expect(find.text("Freshers' Mixer"), findsOneWidget);

    for (final tab in ['Places', 'Explore', 'Search']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.enterText(find.byType(TextField), 'cycling');
    await tester.pumpAndSettle();
    expect(find.text('Cycling Gang'), findsWidgets);
  });

  testWidgets('no overflow on a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _start(tester, size: const Size(340, 640));
    await tester.tap(find.text('Coffee Cupping 101'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
