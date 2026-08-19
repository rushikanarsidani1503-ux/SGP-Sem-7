import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Dedicated, visually distinct emergency screen. Reached from the home
/// dashboard's emergency icon, or automatically surfaced when the risk
/// engine flags an EMERGENCY result (Phase 9).
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _call108() async {
    final uri = Uri(scheme: 'tel', path: '108');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB71C1C),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle),
                child: const Icon(Icons.warning_rounded, color: Colors.white, size: 64),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('EMERGENCY', style: AppTypography.displayLarge(Colors.white), textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Possible medical emergency.\nSeek immediate medical attention.',
                style: AppTypography.bodyLarge(Colors.white.withOpacity(0.92)),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _call108,
                  icon: const Icon(Icons.call, color: Color(0xFFB71C1C), size: 22),
                  label: Text('CALL 108', style: AppTypography.labelLarge(const Color(0xFFB71C1C))),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.local_hospital_outlined, color: Colors.white),
                  label: Text('Find Emergency Care', style: AppTypography.labelLarge(Colors.white)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white, width: 1.4),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}
