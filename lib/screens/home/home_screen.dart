import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../services/bloom_provider.dart';
import '../../models/cycle.dart';
import '../../theme/bloom_theme.dart';
import '../../theme/design_system.dart';
import '../../models/day_note.dart';
import '../calendar/calendar_screen.dart';
import '../../widgets/log_period_dialog.dart';
import '../day/day_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _getCyclePhaseSubtitle(BloomProvider prov) {
    final day = prov.currentDay;
    if (prov.isOnPeriod) {
      return 'Period · Day ${day ?? 1}';
    }
    if (day == null) {
      return 'Log your first period';
    }
    final avgCycle = prov.averageCycleLength;
    final avgPeriod = prov.averagePeriodLength;
    if (day <= avgPeriod) {
      return 'Menstrual phase';
    } else if (day <= (avgCycle ~/ 2) - 2) {
      return 'Follicular phase';
    } else if (day <= (avgCycle ~/ 2) + 2) {
      return 'Ovulatory phase';
    } else {
      return 'Luteal phase';
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<BloomProvider>();
    final now = DateTime.now();
    final p = BloomPalette.of(context);
    final t = Theme.of(context).textTheme;
    final active = prov.isOnPeriod;
    final day = prov.currentDay;
    final next = prov.predictedNextStart;
    final note = prov.notes
        .where((n) => DateUtils.isSameDay(now, n.date))
        .firstOrNull;
    void open(DateTime date) => Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => DayDetailScreen(date: date)));
    final desktop = MediaQuery.sizeOf(context).width >= 820;
    final journal = ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        BloomPageHeader(
          title: 'Today',
          subtitle: DateFormat('EEEE, MMMM d').format(now),
          actions: [
            if (prov.syncService.isPartnerLinked)
              Icon(Icons.link, color: p.fertile),
            TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/ai'),
              icon: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: const Text('Bloom AI'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            for (var i = 6; i >= 0; i--)
              Builder(
                builder: (context) {
                  final date = DateUtils.addDaysToDate(now, -i);
                  final logged = prov.notes.any(
                    (n) => DateUtils.isSameDay(n.date, date),
                  );
                  final period = prov.periodDays.any(
                    (d) => DateUtils.isSameDay(d, date),
                  );
                  return Expanded(
                    child: Tooltip(
                      message: DateFormat.yMMMd().format(date),
                      child: InkWell(
                        onTap: () => open(date),
                        borderRadius: BorderRadius.circular(12),
                        child: Column(
                          children: [
                            Text(
                              DateFormat.E().format(date),
                              style: t.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: i == 0
                                  ? p.period
                                  : period
                                  ? p.periodContainer
                                  : Colors.transparent,
                              child: Text(
                                '${date.day}',
                                style: t.titleMedium?.copyWith(
                                  color: i == 0 ? p.surface : p.ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            CircleAvatar(
                              radius: 2.5,
                              backgroundColor: logged
                                  ? p.notes
                                  : period
                                  ? p.period
                                  : Colors.transparent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: p.periodContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.water_drop_outlined, color: p.period, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    day == null ? 'Cycle tracking' : 'Cycle day $day',
                    style: t.labelLarge?.copyWith(color: p.period),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                day == null
                    ? 'When did your period start?'
                    : _getCyclePhaseSubtitle(prov),
                style: t.headlineLarge,
              ),
              const SizedBox(height: 6),
              Text(
                next == null
                    ? 'Log today’s start or choose an earlier date.'
                    : 'Next period estimated for ${DateFormat.MMMMd().format(next)}',
                style: t.bodyMedium,
              ),
              if (day != null) ...[
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: (day / prov.averageCycleLength).clamp(0.0, 1.0),
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: Colors.white,
                  minHeight: 6,
                ),
                const SizedBox(height: 8),
                Text(
                  'Average cycle · ${prov.averageCycleLength} days     Period · ${prov.averagePeriodLength} days',
                  style: t.bodySmall,
                ),
              ],
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onPressed: () =>
                        active ? prov.endPeriod() : prov.startPeriod(),
                    icon: Icon(active ? Icons.check : Icons.add, size: 18),
                    label: Text(active ? 'End Period' : 'Log Period'),
                  ),
                  TextButton(
                    onPressed: () => LogPeriodDialog.show(context),
                    child: const Text('Log Past Period'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: Text('Daily check-in', style: t.headlineMedium)),
            TextButton.icon(
              onPressed: () => open(now),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Daily Note'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _CheckIn(note: note, date: now),
        if (!desktop)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _pickDateForNote(context),
              icon: const Icon(Icons.event_outlined, size: 17),
              label: const Text('Note for another day'),
            ),
          ),
        if (prov.cycles.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text('Recent cycles', style: t.headlineSmall),
          for (final c in prov.cycles.take(4))
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _CycleRow(
                cycle: c,
                color: p.period,
                background: p.periodContainer,
                onDelete: c.id == null
                    ? null
                    : () => _confirmDeleteCycle(context, prov, c.id!),
              ),
            ),
        ],
        if (prov.dailyAIGreeting?.isNotEmpty == true)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: _InsightCard(
              text: prov.dailyAIGreeting!,
              loading: prov.isAILoading,
              color: p.notes,
              background: p.surface,
              onRefresh: () => prov.refreshDailyAIGreeting(),
            ),
          ),
      ],
    );
    if (!desktop) return journal;
    return Row(
      children: [
        Expanded(flex: 6, child: journal),
        const Expanded(
          flex: 5,
          child: Padding(
            padding: EdgeInsets.fromLTRB(4, 20, 24, 0),
            child: CalendarScreen(embedded: true),
          ),
        ),
      ],
    );
  }

  static Future<void> _confirmDeleteCycle(
    BuildContext context,
    BloomProvider prov,
    int id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete cycle?'),
        content: const Text(
          'Are you sure you want to remove this logged cycle?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomPalette.of(ctx).period,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await prov.deleteCycle(id);
    }
  }

  static Future<void> _pickDateForNote(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && context.mounted) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => DayDetailScreen(date: picked)));
    }
  }
}

class _CheckIn extends StatefulWidget {
  final DayNote? note;
  final DateTime date;
  const _CheckIn({required this.note, required this.date});
  @override
  State<_CheckIn> createState() => _CheckInState();
}

class _CheckInState extends State<_CheckIn> {
  bool saving = false;
  Future<void> save(DayNote note) async {
    if (saving) return;
    setState(() => saving = true);
    try {
      await context.read<BloomProvider>().saveNote(
        note.copyWith(updatedAt: DateTime.now()),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save this check-in.')),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.note ?? DayNote(date: DateUtils.dateOnly(widget.date));
    final t = Theme.of(context).textTheme;
    Widget options(List<String> values, bool flow) => Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final v in values)
          ChoiceChip(
            label: Text(v),
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            showCheckmark: false,
            selected: flow ? n.flowLevel == v : n.symptoms.contains(v),
            onSelected: saving
                ? null
                : (selected) => save(
                    flow
                        ? n.copyWith(flowLevel: v)
                        : n.copyWith(
                            symptoms: selected
                                ? [...n.symptoms, v]
                                : (List.of(n.symptoms)..remove(v)),
                          ),
                  ),
          ),
      ],
    );
    return BloomGroup(
      padding: const EdgeInsets.all(16),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Flow', style: t.titleMedium),
            const SizedBox(height: 6),
            options(['None', 'Light', 'Medium', 'Heavy'], true),
            const Divider(height: 28),
            Text('Symptoms', style: t.titleMedium),
            const SizedBox(height: 6),
            options(
              {
                'Cravings',
                'Bloating',
                'Fatigue',
                'Headache',
                'Backache',
                'Nausea',
                ...n.symptoms,
              }.toList(),
              false,
            ),
            if (widget.note != null || saving) ...[
              const SizedBox(height: 10),
              Text(
                saving ? 'Saving…' : 'Saved in today’s note',
                style: t.bodySmall,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  final String text;
  final bool loading;
  final Color color;
  final Color background;
  final VoidCallback onRefresh;

  const _InsightCard({
    required this.text,
    required this.loading,
    required this.color,
    required this.background,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final p = BloomPalette.of(context);
    return BloomDesign.card(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(BloomDesign.radiusSm),
            ),
            child: Icon(Icons.auto_awesome, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: p.inkLight,
                  height: 1.45,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: loading ? null : onRefresh,
            iconSize: 18,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            padding: EdgeInsets.zero,
            icon: loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(Icons.refresh_rounded, color: p.muted),
            tooltip: 'Refresh',
          ),
        ],
      ),
    );
  }
}

class _CycleRow extends StatelessWidget {
  final Cycle cycle;
  final Color color;
  final Color background;
  final VoidCallback? onDelete;

  const _CycleRow({
    required this.cycle,
    required this.color,
    required this.background,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final p = BloomPalette.of(context);
    final theme = Theme.of(context);

    final duration = cycle.periodLength != null
        ? '${cycle.periodLength} days period'
        : cycle.endDate != null
        ? '${cycle.daysSinceStart} days'
        : 'Ongoing period';

    return BloomDesign.card(
      padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(BloomDesign.radiusSm),
            ),
            child: Icon(Icons.water_drop_outlined, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('MMMM d, yyyy').format(cycle.startDate),
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  duration,
                  style: theme.textTheme.bodySmall?.copyWith(color: p.muted),
                ),
              ],
            ),
          ),
          if (cycle.endDate == null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Active',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontVariations: const [FontVariation('wght', 600)],
                  color: color,
                ),
              ),
            )
          else if (onDelete != null)
            IconButton(
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 19,
                color: p.muted,
              ),
              tooltip: 'Delete',
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}
