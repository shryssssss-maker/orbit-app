import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orbit/motion/opening.dart';

void main() {
  test('grows from nothing, breathes in, then rushes past the screen', () {
    const end = 20.0;
    expect(OpeningMotion.scaleAt(0, end), 0);
    expect(OpeningMotion.scaleAt(0.02, end), lessThan(0.1));
    expect(OpeningMotion.scaleAt(OpeningMotion.grow, end), closeTo(1, 0.03));
    expect(OpeningMotion.scaleAt(OpeningMotion.grow + OpeningMotion.breathe, end),
      closeTo(0.9, 0.001));
    expect(OpeningMotion.scaleAt(OpeningMotion.total, end), closeTo(end, end * 0.01));
    expect(OpeningMotion.revealAt(OpeningMotion.grow), 0);
    expect(OpeningMotion.appScaleAt(OpeningMotion.total), closeTo(1, 1e-6));
  });

  test('never jumps between frames', () {
    const step = 1 / 120;
    var previous = OpeningMotion.scaleAt(0, 20);
    for (var t = step; t <= OpeningMotion.total; t += step) {
      final now = OpeningMotion.scaleAt(t, 20);
      expect((now - previous).abs(), lessThan(0.05 + previous * 0.16), reason: 'at $t');
      previous = now;
    }
  });

  testWidgets('hands over to the app and keeps its state', (tester) async {
    var builds = 0;
    var taps = 0;
    final app = MaterialApp(
      builder: (_, child) => Opening(child: child!),
      home: _Probe(onInit: () => builds++, onTap: () => taps++),
    );
    await tester.pumpWidget(app);
    await tester.tap(find.text('app'), warnIfMissed: false);
    expect(taps, 0, reason: 'covered while opening');
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('app'));
    expect(taps, 1);
    expect(builds, 1);
  });
}

class _Probe extends StatefulWidget {
  const _Probe({required this.onInit, required this.onTap});
  final VoidCallback onInit, onTap;
  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) =>
      Center(child: GestureDetector(onTap: widget.onTap, child: const Text('app')));
}
