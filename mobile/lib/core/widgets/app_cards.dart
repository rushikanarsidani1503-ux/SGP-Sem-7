import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Section header used across list/dashboard screens, with optional
/// trailing "See all" action.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const SectionHeader({super.key, required this.title, this.actionLabel, this.onActionTap});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.headlineSmall?.color;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTypography.titleLarge(textColor ?? AppColors.lightTextPrimary)),
          if (actionLabel != null)
            GestureDetector(
              onTap: onActionTap,
              child: Text(actionLabel!, style: AppTypography.labelMedium(AppColors.primary)),
            ),
        ],
      ),
    );
  }
}

/// The main hero "MedVision AI" card on the home dashboard, with quick
/// entry points into symptom checking and image analysis.
class AIAnalysisCard extends StatelessWidget {
  final VoidCallback onCheckSymptoms;
  final VoidCallback onAnalyzeImage;

  const AIAnalysisCard({super.key, required this.onCheckSymptoms, required this.onAnalyzeImage});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.aiGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.floating(Theme.of(context).brightness == Brightness.dark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('MedVision AI', style: AppTypography.headlineSmall(Colors.white)),
                    Text('AI-Assisted Health Analysis',
                        style: AppTypography.bodySmall(Colors.white.withOpacity(0.9))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onCheckSymptoms,
                  icon: const Icon(Icons.checklist_rtl_rounded, color: AppColors.primaryDark, size: 18),
                  label: Text('Check Symptoms', style: AppTypography.labelMedium(AppColors.primaryDark)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onAnalyzeImage,
                  icon: const Icon(Icons.image_search_rounded, color: Colors.white, size: 18),
                  label: Text('Analyze Image', style: AppTypography.labelMedium(Colors.white)),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white, width: 1.3)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Generic bordered card wrapper matching the app's card theme, used as a
/// base for report/appointment/history rows.
class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const AppCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(AppSpacing.lg)});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Compact metric tile for the health dashboard (weight, BP, heart rate...).
class HealthMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final bool manuallyEntered;

  const HealthMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    this.manuallyEntered = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.lightTextPrimary;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              if (manuallyEntered)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text('Manual', style: AppTypography.labelSmall(AppColors.secondaryDark)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: AppTypography.headlineMedium(textColor)),
              const SizedBox(width: 4),
              Text(unit, style: AppTypography.bodySmall(AppColors.lightTextMuted)),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.bodySmall(AppColors.lightTextMuted)),
        ],
      ),
    );
  }
}

/// Row card representing a stored PDF health report.
class ReportCard extends StatelessWidget {
  final String title;
  final String date;
  final String type; // Symptom / Image / Combined
  final VoidCallback onView;
  final VoidCallback onShare;

  const ReportCard({
    super.key,
    required this.title,
    required this.date,
    required this.type,
    required this.onView,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.lightTextPrimary;
    return AppCard(
      onTap: onView,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(Icons.description_outlined, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.titleMedium(textColor)),
                const SizedBox(height: 2),
                Text('$type • $date', style: AppTypography.bodySmall(AppColors.lightTextMuted)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.ios_share_rounded, size: 20), onPressed: onShare),
        ],
      ),
    );
  }
}
