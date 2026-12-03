import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/mindfulness_models.dart';
import '../state/sora_state.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key, required this.state});

  final SoraState state;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  MoodType _composerMood = MoodType.grateful;
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _saveNote() {
    if (_noteController.text.trim().isEmpty) return;
    widget.state.addJournalEntry(
      mood: _composerMood,
      note: _noteController.text,
    );
    _noteController.clear();
    FocusScope.of(context).unfocus();
  }

  String _relativeDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 2) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final weekly = widget.state.weeklyMinutes;
    final maxMin = math.max(10, weekly.reduce(math.max));
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'Today'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 165),
      children: [
        Text('Journal & Insights', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          '${widget.state.totalWeeklyMinutes} mindful minutes over the last 7 days.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),

        // Weekly Stillness Bar Chart
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Weekly Stillness', style: theme.textTheme.titleMedium),
                const SizedBox(height: 18),
                SizedBox(
                  height: 112,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(weekly.length, (i) {
                      final isToday = i == weekly.length - 1;
                      final ratio = weekly[i] / maxMin;
                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${weekly[i]}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 11,
                                fontWeight: isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 380),
                              curve: Curves.easeOutCubic,
                              height: math.max(10.0, 64.0 * ratio),
                              width: 22,
                              decoration: BoxDecoration(
                                color: isToday
                                    ? scheme.primary
                                    : scheme.primary.withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              dayLabels[i],
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 11,
                                color: isToday ? scheme.primary : null,
                                fontWeight: isToday
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Micro-Journal Composer
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('One-Line Reflection', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Offload a thought or note one thing you feel grateful for.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MoodType.values.map((mood) {
                    final selected = _composerMood == mood;
                    return GestureDetector(
                      onTap: () => setState(() => _composerMood = mood),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? scheme.primary
                              : scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          mood.label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? scheme.onPrimary
                                : scheme.onSurface,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _noteController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Write a calm thought...',
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: _saveNote,
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text('Save Entry'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Timeline Entries
        Text('Recent Reflections', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        ...widget.state.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(entry.mood.icon, size: 18, color: scheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          entry.beforeMood != null
                              ? '${entry.beforeMood!.label} → ${entry.mood.label}'
                              : entry.mood.label,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _relativeDate(entry.timestamp),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(entry.note, style: theme.textTheme.bodyLarge),
                    if (entry.sessionMinutes != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${entry.sessionMinutes} min breathwork session',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 12,
                          color: scheme.secondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
