import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/data/dummy_data.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_cards.dart';
import '../../core/widgets/risk_badge.dart';
import '../../providers/auth_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.headlineMedium?.color ?? AppColors.lightTextPrimary;

    // Firebase Auth only carries name/email — same fallback pattern used on
    // the Profile screen: prefer the real signed-in user's display name,
    // fall back to dummy data only if it's somehow empty.
    final authUser = context.watch<AuthProvider>().user;
    final displayName = (authUser?.displayName?.trim().isNotEmpty ?? false)
        ? authUser!.displayName!
        : DummyData.currentUser.name;
    final firstName = displayName.split(' ').first;

    final upcoming = DummyData.appointments.firstWhere((a) => a.status == 'Upcoming', orElse: () => DummyData.appointments.first);
    final recent = DummyData.symptomAssessments.first;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => Future.delayed(const Duration(milliseconds: 600)),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${_greeting()}, $firstName', style: AppTypography.headlineMedium(textColor)),
                        const SizedBox(height: 2),
                        Text('How are you feeling today?', style: AppTypography.bodyMedium(AppColors.lightTextMuted)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.riskEmergency.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.emergency_share_rounded, color: AppColors.riskEmergency),
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.emergency),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              AIAnalysisCard(
                onCheckSymptoms: () => Navigator.of(context).pushNamed(AppRoutes.symptomFlow),
                onAnalyzeImage: () => Navigator.of(context).pushNamed(AppRoutes.imageAnalysis),
              ),
              const SizedBox(height: AppSpacing.xxl),
              SectionHeader(title: 'Quick Actions'),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                children: [
                  _QuickAction(icon: Icons.checklist_rtl_rounded, label: 'Symptoms', onTap: () => Navigator.of(context).pushNamed(AppRoutes.symptomFlow)),
                  _QuickAction(icon: Icons.image_search_rounded, label: 'Image', onTap: () => Navigator.of(context).pushNamed(AppRoutes.imageAnalysis)),
                  _QuickAction(icon: Icons.support_agent_rounded, label: 'AI Chat', onTap: () => Navigator.of(context).pushNamed(AppRoutes.chat)),
                  _QuickAction(icon: Icons.calendar_month_rounded, label: 'Appointments', onTap: () => Navigator.of(context).pushNamed(AppRoutes.appointments)),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: 'Recent Analysis', actionLabel: 'See all', onActionTap: () => Navigator.of(context).pushNamed(AppRoutes.history)),
              AppCard(
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.symptomResult),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.checklist_rtl_rounded, color: AppColors.primary),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(recent.predictedCondition, style: AppTypography.titleMedium(textColor)),
                          const SizedBox(height: 2),
                          Text(recent.symptoms.join(', '), style: AppTypography.bodySmall(AppColors.lightTextMuted)),
                        ],
                      ),
                    ),
                    RiskBadge(level: recent.riskLevel),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: 'Upcoming Appointment', actionLabel: 'View all', onActionTap: () => Navigator.of(context).pushNamed(AppRoutes.appointments)),
              AppCard(
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.appointments),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primaryLight,
                      child: Text(upcoming.doctor.name[0], style: AppTypography.titleMedium(AppColors.primary)),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(upcoming.doctor.name, style: AppTypography.titleMedium(textColor)),
                          const SizedBox(height: 2),
                          Text(upcoming.doctor.specialty, style: AppTypography.bodySmall(AppColors.lightTextMuted)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.lightTextMuted),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: 'Health Overview'),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.4,
                children: const [
                  HealthMetricCard(label: 'Weight', value: '68', unit: 'kg', icon: Icons.monitor_weight_outlined, manuallyEntered: true),
                  HealthMetricCard(label: 'Blood Pressure', value: '118/76', unit: 'mmHg', icon: Icons.favorite_outline_rounded, manuallyEntered: true),
                  HealthMetricCard(label: 'Heart Rate', value: '72', unit: 'bpm', icon: Icons.monitor_heart_outlined, manuallyEntered: true),
                  HealthMetricCard(label: 'Temperature', value: '98.4', unit: '°F', icon: Icons.thermostat_outlined, manuallyEntered: true),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: 'Medication Reminder', actionLabel: 'Manage', onActionTap: () {}),
              ...DummyData.medications.map(
                (m) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.medication_outlined, color: AppColors.secondaryDark),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${m.name} • ${m.dose}', style: AppTypography.titleMedium(textColor)),
                              const SizedBox(height: 2),
                              Text('${m.frequency} • ${m.time}', style: AppTypography.bodySmall(AppColors.lightTextMuted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).textTheme.bodySmall?.color ?? AppColors.lightTextMuted;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(height: 6),
          Text(label, style: AppTypography.labelSmall(textColor), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
