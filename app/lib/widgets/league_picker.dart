import 'dart:async';

import 'package:flutter/material.dart';

import '../data/leagues.dart';
import '../l10n/l10n.dart';
import '../theme/usa94_theme.dart';

/// Searchable league dropdown, filtered by the selected pack/scope.
class LeaguePicker extends StatelessWidget {
  const LeaguePicker({
    super.key,
    required this.pack,
    required this.value,
    required this.onChanged,
  });

  final String pack;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = leaguesForPack(pack);
    final selected = options.contains(value) ? value : 'all';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Usa94Colors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Usa94Colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('leagueTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.t('leagueHint'),
            style: const TextStyle(color: Usa94Colors.muted, height: 1.4),
          ),
          const SizedBox(height: 12),
          Material(
            color: Usa94Colors.surface,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final picked = await showModalBottomSheet<String>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Usa94Colors.paper,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                  ),
                  builder: (ctx) => _LeagueSheet(
                    pack: pack,
                    current: selected,
                  ),
                );
                if (picked != null) onChanged(picked);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events_outlined, color: Usa94Colors.gold),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.t(leagueL10n[selected] ?? 'leagueAll'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const Icon(Icons.search, color: Usa94Colors.muted),
                    const SizedBox(width: 6),
                    const Icon(Icons.expand_more, color: Usa94Colors.muted),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeagueSheet extends StatefulWidget {
  const _LeagueSheet({required this.pack, required this.current});

  final String pack;
  final String current;

  @override
  State<_LeagueSheet> createState() => _LeagueSheetState();
}

class _LeagueSheetState extends State<_LeagueSheet> {
  final _query = TextEditingController();
  String _debounced = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      setState(() => _debounced = value.trim().toLowerCase());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final q = _debounced;
    final options = leaguesForPack(widget.pack).where((id) {
      if (q.isEmpty) return true;
      return l10n.t(leagueL10n[id]!).toLowerCase().contains(q);
    }).toList();

    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Usa94Colors.line,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _query,
              autofocus: true,
              onChanged: _onQueryChanged,
              decoration: InputDecoration(
                labelText: l10n.t('leagueSearch'),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                itemCount: options.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final id = options[i];
                  final selected = id == widget.current;
                  return ListTile(
                    title: Text(
                      l10n.t(leagueL10n[id]!),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: selected ? Usa94Colors.gold : Usa94Colors.ink,
                      ),
                    ),
                    trailing: selected
                        ? const Icon(Icons.check_circle, color: Usa94Colors.gold)
                        : null,
                    onTap: () => Navigator.pop(context, id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
