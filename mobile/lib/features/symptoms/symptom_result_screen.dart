import 'package:flutter/material.dart';
import '../../core/data/dummy_data.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_cards.dart';
import '../../core/widgets/medical_disclaimer.dart';
import '../../core/widgets/risk_badge.dart';

class SymptomResultScreen extends StatelessWidget {
  const SymptomResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final result = DummyData.symptomAssessments.first;
    final textColor = Theme.of(context).textTheme.headlineSmall?.color ?? AppColors.lightTextPrimary;
    final isEmergency = result.riskLevel == 'EMERGENCY';

    return Scaffold(
      appBar: AppBar(title: const Text('AI Analysis Result')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            if (isEmergency) ...[
              EmergencyCard(onCallPressed: () => Navigator.of(context).pushNamed(AppRoutes.emergency)),
              const SizedBox(height: AppSpacing.lg),
            ],
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.lightBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                      Text('AI Analysis Complete', style: AppTypography.titleMedium(AppColors.success)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Prediction', style: AppTypography.labelSmall(AppColors.lightTextMuted)),
                  const SizedBox(height: 4),
                  Text(result.predictedCondition, style: AppTypography.headlineMedium(textColor)),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Confidence', style: AppTypography.labelSmall(AppColors.lightTextMuted)),
                            const SizedBox(height: 4),
                            Text('${(result.confidence * 100).toStringAsFixed(0)}%', style: AppTypography.titleLarge(textColor)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Risk', style: AppTypography.labelSmall(AppColors.lightTextMuted)),
                          const SizedBox(height: 4),
                          RiskBadge(level: result.riskLevel, large: true),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(title: 'Reported Symptoms'),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: result.symptoms
                  .map((s) => Chip(label: Text(s), backgroundColor: AppColors.primaryLight))
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(title: 'Recommended Next Step'),
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.medical_information_outlined, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Consider consulting a general physician within the next few days to confirm this AI-assisted screening.',
                      style: AppTypography.bodyMedium(textColor),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Ask AI Assistant',
                    icon: Icons.support_agent_rounded,
                    onPressed: () => Navigator.of(context).pushNamed(AppRoutes.chat),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: PrimaryButton(
                    label: 'Generate Report',
                    icon: Icons.description_outlined,
                    onPressed: () => Navigator.of(context).pushNamed(AppRoutes.reports),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const MedicalDisclaimer(),
          ],
        ),
      ),
    );
  }
}
