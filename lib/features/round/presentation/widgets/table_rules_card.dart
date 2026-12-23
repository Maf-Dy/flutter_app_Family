import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';

/// Who starts and how to play, for the moment the phone goes down on the table.
class TableRulesCard extends StatelessWidget {
  const TableRulesCard({super.key, required this.starter});

  final String starter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.tableStarts(starter), style: theme.textTheme.headlineSmall),
            const SizedBox(height: 10),
            for (final (icon, text) in [
              (Icons.record_voice_over_rounded, l10n.tableAsk),
              (Icons.check_circle_rounded, l10n.tableRight),
              (Icons.cancel_rounded, l10n.tableWrong),
              (Icons.emoji_events_rounded, l10n.tableWin),
            ])
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 22, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
