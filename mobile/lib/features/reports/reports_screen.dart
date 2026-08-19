import 'package:flutter/material.dart';
import '../../core/data/dummy_data.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_cards.dart';
import '../../core/widgets/app_states.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  String _formatDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';

  @override
  Widget build(BuildContext context) {
    final reports = DummyData.reports;
    return Scaffold(
      appBar: AppBar(title: const Text('Health Reports')),
      body: SafeArea(
        child: reports.isEmpty
            ? const Center(
                child: EmptyState(
                  icon: Icons.description_outlined,
                  title: 'No reports yet',
                  message: 'Complete a symptom or image analysis to generate your first report.',
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: reports.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, i) {
                  final r = reports[i];
                  return ReportCard(
                    title: r.title,
                    date: _formatDate(r.date),
                    type: r.type,
                    onView: () => _showViewSheet(context, r.title),
                    onShare: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Sharing "${r.title}"… (PDF export in Phase 11)')),
                    ),
                  );
                },
              ),
      ),
    );
  }

  void _showViewSheet(BuildContext context, String title) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.picture_as_pdf_outlined, size: 40, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            const Text('Full PDF generation will be wired up once the FastAPI report service is built (Phase 11).'),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
