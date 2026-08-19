import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/data/dummy_data.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_cards.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/auth_provider.dart';
import '../history/history_screen.dart';
import '../reports/reports_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.headlineSmall?.color ?? AppColors.lightTextPrimary;
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final authProvider = context.watch<AuthProvider>();

    // Firebase Auth only carries name/email — richer profile fields (phone,
    // DOB, etc.) will come from the FastAPI/SQLite `profiles` table once
    // Phase 3 exists. Fall back to DummyData only for a display name if the
    // Firebase user somehow has none set.
    final displayName = (authProvider.user?.displayName?.trim().isNotEmpty ?? false)
        ? authProvider.user!.displayName!
        : DummyData.currentUser.name;
    final email = authProvider.user?.email ?? DummyData.currentUser.email;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.primaryLight,
                  child: Text(displayName[0], style: AppTypography.headlineMedium(AppColors.primary)),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName, style: AppTypography.headlineSmall(textColor)),
                      const SizedBox(height: 2),
                      Text(email, style: AppTypography.bodySmall(AppColors.lightTextMuted)),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () {}),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(title: 'Family Profiles', actionLabel: 'Add', onActionTap: () {}),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: DummyData.familyProfiles.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                itemBuilder: (context, i) {
                  final p = DummyData.familyProfiles[i];
                  return Column(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.secondary.withOpacity(0.15),
                        child: Text(p.name[0], style: AppTypography.titleMedium(AppColors.secondaryDark)),
                      ),
                      const SizedBox(height: 6),
                      Text(p.relation, style: AppTypography.labelSmall(AppColors.lightTextMuted)),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Health', style: AppTypography.titleLarge(textColor)),
            const SizedBox(height: AppSpacing.sm),
            _ProfileTile(
              icon: Icons.history_rounded,
              label: 'Health History',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HistoryScreen())),
            ),
            _ProfileTile(
              icon: Icons.description_outlined,
              label: 'My Reports',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportsScreen())),
            ),
            _ProfileTile(icon: Icons.medication_outlined, label: 'Medication Reminders', onTap: () {}),
            const SizedBox(height: AppSpacing.xl),
            Text('Preferences', style: AppTypography.titleLarge(textColor)),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.dark_mode_outlined, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text('Dark Mode', style: AppTypography.bodyLarge(textColor))),
                  Switch(
                    value: themeProvider.isDarkMode,
                    activeColor: AppColors.primary,
                    onChanged: (_) => themeProvider.toggleTheme(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              onTap: () => _showLanguagePicker(context, localeProvider),
              child: Row(
                children: [
                  const Icon(Icons.language_rounded, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text('Language', style: AppTypography.bodyLarge(textColor))),
                  Text(localeProvider.languageLabel, style: AppTypography.bodyMedium(AppColors.lightTextMuted)),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.lightTextMuted),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _ProfileTile(icon: Icons.notifications_outlined, label: 'Notification Settings', onTap: () {}),
            _ProfileTile(icon: Icons.privacy_tip_outlined, label: 'Privacy & Security', onTap: () {}),
            _ProfileTile(icon: Icons.help_outline_rounded, label: 'Help & Support', onTap: () {}),
            const SizedBox(height: AppSpacing.xl),
            _ProfileTile(
              icon: Icons.logout_rounded,
              label: 'Log Out',
              color: AppColors.error,
              onTap: () => _confirmLogout(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out of MedVision AI?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Log Out', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  void _showLanguagePicker(BuildContext context, LocaleProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final lang in ['English', 'हिन्दी (Hindi)', 'ગુજરાતી (Gujarati)'])
              ListTile(
                title: Text(lang),
                trailing: provider.languageLabel == lang ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
                onTap: () {
                  provider.setLanguage(lang);
                  Navigator.of(context).pop();
                },
              ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _ProfileTile({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final textColor = color ?? Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.lightTextPrimary;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: color ?? AppColors.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(label, style: AppTypography.bodyLarge(textColor))),
            Icon(Icons.chevron_right_rounded, color: AppColors.lightTextMuted),
          ],
        ),
      ),
    );
  }
}
