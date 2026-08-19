import 'package:flutter/material.dart';
import '../../core/data/dummy_data.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_cards.dart';
import '../../core/widgets/medical_disclaimer.dart';
import '../../core/widgets/risk_badge.dart';

class ImageResultScreen extends StatelessWidget {
  const ImageResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final result = DummyData.imageAnalyses.first;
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
            Text(result.prediction, style: AppTypography.headlineMedium(textColor)),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Confidence', style: AppTypography.labelSmall(AppColors.lightTextMuted)),
                    const SizedBox(height: 4),
                    Text('${(result.confidence * 100).toStringAsFixed(0)}%', style: AppTypography.titleLarge(textColor)),
                  ],
                ),
                const SizedBox(width: AppSpacing.xxl),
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
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(child: _ImagePane(label: 'Original Image', icon: Icons.image_outlined)),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _ImagePane(label: 'Grad-CAM Heatmap', icon: Icons.local_fire_department_outlined)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                "Highlighted regions represent areas that influenced the AI model's "
                "prediction. They do not prove that disease is present.",
                style: AppTypography.bodySmall(AppColors.primaryDark),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(title: 'Recommended Next Step'),
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.medical_information_outlined, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Share this result with a radiologist or physician for a confirmed clinical diagnosis.',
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

class _ImagePane extends StatelessWidget {
  final String label;
  final IconData icon;
  const _ImagePane({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 150,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
          child: Icon(icon, color: AppColors.lightTextMuted, size: 32),
        ),
        const SizedBox(height: 6),
        Text(label, style: AppTypography.labelSmall(AppColors.lightTextMuted)),
      ],
    );
  }
}
