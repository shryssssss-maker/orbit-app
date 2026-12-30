import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../motion/pressable.dart';
import '../theme/orbit_theme.dart';
import '../widgets/controls.dart';
import '../widgets/event_tiles.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _fill(String value) {
    _text.text = value;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final q = _text.text.trim().toLowerCase();
    bool hit(List<String> fields) => fields.any((f) => f.toLowerCase().contains(q));
    final events = q.isEmpty
        ? const <OrbitEvent>[]
        : ref.watch(eventsProvider)
            .where((e) => hit([e.title, e.venue, e.interest.label])).toList();
    final clubs = q.isEmpty
        ? const <Club>[]
        : ref.watch(clubsProvider)
            .where((c) => hit([c.name, c.handle, c.category])).toList();

    return ListView(
      padding: EdgeInsets.fromLTRB(OrbitSpace.card,
        MediaQuery.paddingOf(context).top + 14, OrbitSpace.card,
        32 + MediaQuery.viewInsetsOf(context).bottom),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          child: Text('Search', style: OrbitText.display),
        ),
        Container(
          height: 52,
          padding: const EdgeInsets.only(left: 16, right: 6),
          decoration: ShapeDecoration(
            color: OrbitColors.surface,
            shape: squircle(OrbitRadius.button, side: hairline)),
          child: Row(
            children: [
              Icon(LucideIcons.search, size: 20, color: OrbitColors.text2),
              SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _text,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  cursorColor: OrbitColors.accent,
                  style: OrbitText.row.copyWith(fontWeight: FontWeight.w500),
                  decoration: InputDecoration.collapsed(
                    hintText: 'Events, clubs or places',
                    hintStyle: OrbitText.row.copyWith(
                      fontWeight: FontWeight.w500, color: OrbitColors.text3)),
                ),
              ),
              if (q.isNotEmpty)
                RoundIcon(icon: LucideIcons.x, label: 'Clear',
                  onTap: () => _fill('')),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (q.isEmpty)
          for (final i in Interest.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Pressable(
                scale: 0.98,
                onTap: () => _fill(i.label),
                child: OrbitCard(
                  padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
                  child: Row(
                    children: [
                      Container(
                        width: 54, height: 54,
                        decoration: ShapeDecoration(
                          color: OrbitColors.page, shape: squircle(17, side: hairline)),
                        child: Icon(i.icon, size: 24, color: OrbitColors.text),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(i.label, style: OrbitText.row)),
                      Icon(LucideIcons.chevronRight, size: 18, color: OrbitColors.text3),
                    ],
                  ),
                ),
              ),
            )
        else if (events.isEmpty && clubs.isEmpty)
          EmptyNote(title: 'Nothing found for "${_text.text.trim()}"'),
        for (final c in clubs)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ClubRow(c, key: ValueKey(c.id))),
        for (final e in events)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: EventRow(e, boxed: true, key: ValueKey(e.id))),
      ],
    );
  }
}
