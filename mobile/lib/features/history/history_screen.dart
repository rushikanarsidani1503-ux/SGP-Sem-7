import 'package:flutter/material.dart';
import '../../core/data/dummy_data.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_cards.dart';
import '../../core/widgets/app_states.dart';
import '../../core/widgets/risk_badge.dart';

enum _Filter { all, symptoms, images, appointments, reports }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _Filter _filter = _Filter.all;

  String _fmt(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.lightTextPrimary;

    final items = <_TimelineItem>[
      ...DummyData.symptomAssessments.map((s) => _TimelineItem(
            type: _Filter.symptoms,
            icon: Icons.checklist_rtl_rounded,
            title: s.predictedCondition,
            subtitle: s.symptoms.join(', '),
            date: s.date,
            risk: s.riskLevel,
          )),
      ...DummyData.imageAnalyses.map((i) => _TimelineItem(
            type: _Filter.images,
            icon: Icons.image_search_rounded,
            title: i.prediction,
            subtitle: 'Chest X-Ray Analysis',
            date: i.date,
            risk: i.riskLevel,
          )),
      ...DummyData.appointments.map((a) => _TimelineItem(
            type: _Filter.appointments,
            icon: Icons.calendar_month_rounded,
            title: a.doctor.name,
            subtitle: '${a.doctor.specialty} • ${a.status}',
            date: a.dateTime,
            risk: null,
          )),
      ...DummyData.reports.map((r) => _TimelineItem(
            type: _Filter.reports,
            icon: Icons.description_outlined,
            title: r.title,
            subtitle: r.type,
            date: r.date,
            risk: null,
          )),
    ]..sort((a, b) => b.date.compareTo(a.date));

    final filtered = _filter == _Filter.all ? items : items.where((i) => i.type == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Health History')),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                children: [
                  _FilterChip(label: 'All', selected: _filter == _Filter.all, onTap: () => setState(() => _filter = _Filter.all)),
                  _FilterChip(label: 'Symptoms', selected: _filter == _Filter.symptoms, onTap: () => setState(() => _filter = _Filter.symptoms)),
                  _FilterChip(label: 'Images', selected: _filter == _Filter.images, onTap: () => setState(() => _filter = _Filter.images)),
                  _FilterChip(label: 'Appointments', selected: _filter == _Filter.appointments, onTap: () => setState(() => _filter = _Filter.appointments)),
                  _FilterChip(label: 'Reports', selected: _filter == _Filter.reports, onTap: () => setState(() => _filter = _Filter.reports)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: EmptyState(icon: Icons.history_rounded, title: 'Nothing here yet', message: 'Your activity will show up in this timeline.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, i) {
                        final item = filtered[i];
                        return AppCard(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
                                child: Icon(item.icon, color: AppColors.primary),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.title, style: AppTypography.titleMedium(textColor)),
                                    const SizedBox(height: 2),
                                    Text('${item.subtitle} • ${_fmt(item.date)}', style: AppTypography.bodySmall(AppColors.lightTextMuted)),
                                  ],
                                ),
                              ),
                              if (item.risk != null) RiskBadge(level: item.risk!),
                            ],
                          ),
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

class _TimelineItem {
  final _Filter type;
  final IconData icon;
  final String title;
  final String subtitle;
  final DateTime date;
  final String? risk;

  _TimelineItem({required this.type, required this.icon, required this.title, required this.subtitle, required this.date, required this.risk});
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.lightSurfaceAlt,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Center(
            child: Text(label, style: AppTypography.labelMedium(selected ? Colors.white : AppColors.lightTextMuted)),
          ),
        ),
      ),
    );
  }
}
