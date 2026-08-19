import 'package:flutter/material.dart';
import '../../core/data/dummy_data.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/domain_widgets.dart';

/// Multi-step symptom assessment: Basic info -> Symptoms -> Duration ->
/// Severity -> History -> Review & Analyze.
/// [embedded] = true when shown as the "Analysis" bottom-nav tab (adds no
/// back button); false when pushed from a button ("Check Symptoms").
class SymptomFlowScreen extends StatefulWidget {
  final bool embedded;
  const SymptomFlowScreen({super.key, this.embedded = false});

  @override
  State<SymptomFlowScreen> createState() => _SymptomFlowScreenState();
}

class _SymptomFlowScreenState extends State<SymptomFlowScreen> {
  int _step = 0;
  static const _totalSteps = 6;

  // Step 1
  String? _gender;
  final _ageController = TextEditingController();

  // Step 2
  final Set<String> _selectedSymptoms = {};

  // Step 3
  String _duration = '1-3 days';

  // Step 4
  double _severity = 5;

  // Step 5
  final _historyController = TextEditingController();

  bool _analyzing = false;

  void _next() {
    if (_step < _totalSteps - 1) {
      setState(() => _step++);
    } else {
      _analyze();
    }
  }

  void _back() {
    if (_step == 0) {
      if (!widget.embedded) Navigator.of(context).pop();
      return;
    }
    setState(() => _step--);
  }

  Future<void> _analyze() async {
    setState(() => _analyzing = true);
    // Symptom ML model + risk engine integration happens in Phase 4 & 9.
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() => _analyzing = false);
    Navigator.of(context).pushNamed(AppRoutes.symptomResult);
  }

  bool get _canProceed {
    switch (_step) {
      case 0:
        return _gender != null && _ageController.text.trim().isNotEmpty;
      case 1:
        return _selectedSymptoms.isNotEmpty;
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.headlineSmall?.color ?? AppColors.lightTextPrimary;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        leading: widget.embedded
            ? null
            : IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: _back),
        title: const Text('Symptom Analysis'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: (_step + 1) / _totalSteps,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(4),
                    backgroundColor: AppColors.lightBorder,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Step ${_step + 1} of $_totalSteps', style: AppTypography.labelSmall(AppColors.lightTextMuted)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _buildStep(textColor),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: PrimaryButton(
                label: _step == _totalSteps - 1 ? 'Analyze' : 'Continue',
                onPressed: _canProceed ? _next : null,
                isLoading: _analyzing,
                icon: _step == _totalSteps - 1 ? Icons.auto_awesome : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(Color textColor) {
    switch (_step) {
      case 0:
        return _StepBasicInfo(
          textColor: textColor,
          ageController: _ageController,
          gender: _gender,
          onGenderChanged: (g) => setState(() => _gender = g),
        );
      case 1:
        return _StepSymptoms(
          textColor: textColor,
          selected: _selectedSymptoms,
          onToggle: (s) => setState(() => _selectedSymptoms.contains(s) ? _selectedSymptoms.remove(s) : _selectedSymptoms.add(s)),
        );
      case 2:
        return _StepDuration(
          textColor: textColor,
          value: _duration,
          onChanged: (v) => setState(() => _duration = v),
        );
      case 3:
        return _StepSeverity(
          textColor: textColor,
          value: _severity,
          onChanged: (v) => setState(() => _severity = v),
        );
      case 4:
        return _StepHistory(textColor: textColor, controller: _historyController);
      default:
        return _StepReview(
          textColor: textColor,
          gender: _gender ?? '-',
          age: _ageController.text,
          symptoms: _selectedSymptoms.toList(),
          duration: _duration,
          severity: _severity,
          history: _historyController.text,
        );
    }
  }
}

class _StepBasicInfo extends StatelessWidget {
  final Color textColor;
  final TextEditingController ageController;
  final String? gender;
  final ValueChanged<String> onGenderChanged;

  const _StepBasicInfo({required this.textColor, required this.ageController, required this.gender, required this.onGenderChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Basic Information', style: AppTypography.headlineSmall(textColor)),
        const SizedBox(height: AppSpacing.xs),
        Text('This helps the AI model tailor its assessment.', style: AppTypography.bodyMedium(AppColors.lightTextMuted)),
        const SizedBox(height: AppSpacing.xl),
        TextField(
          controller: ageController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Age', prefixIcon: Icon(Icons.cake_outlined)),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Gender', style: AppTypography.titleSmall(textColor)),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: ['Male', 'Female', 'Other']
              .map((g) => SymptomChip(label: g, selected: gender == g, onTap: () => onGenderChanged(g)))
              .toList(),
        ),
      ],
    );
  }
}

class _StepSymptoms extends StatelessWidget {
  final Color textColor;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  const _StepSymptoms({required this.textColor, required this.selected, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('What symptoms are you experiencing?', style: AppTypography.headlineSmall(textColor)),
        const SizedBox(height: AppSpacing.xs),
        Text('Select all that apply.', style: AppTypography.bodyMedium(AppColors.lightTextMuted)),
        const SizedBox(height: AppSpacing.xl),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: DummyData.commonSymptoms
              .map((s) => SymptomChip(label: s, selected: selected.contains(s), onTap: () => onToggle(s)))
              .toList(),
        ),
      ],
    );
  }
}

class _StepDuration extends StatelessWidget {
  final Color textColor;
  final String value;
  final ValueChanged<String> onChanged;

  const _StepDuration({required this.textColor, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const options = ['Less than a day', '1-3 days', '4-7 days', 'More than a week'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('How long have you had these symptoms?', style: AppTypography.headlineSmall(textColor)),
        const SizedBox(height: AppSpacing.xl),
        ...options.map(
          (o) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _RadioTile(label: o, selected: value == o, onTap: () => onChanged(o)),
          ),
        ),
      ],
    );
  }
}

class _StepSeverity extends StatelessWidget {
  final Color textColor;
  final double value;
  final ValueChanged<double> onChanged;

  const _StepSeverity({required this.textColor, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('How severe is your discomfort?', style: AppTypography.headlineSmall(textColor)),
        const SizedBox(height: AppSpacing.xs),
        Text('1 = mild, 10 = worst possible', style: AppTypography.bodyMedium(AppColors.lightTextMuted)),
        const SizedBox(height: AppSpacing.xxl),
        Text(value.round().toString(), style: AppTypography.displayLarge(AppColors.primary), textAlign: TextAlign.center),
        Slider(
          value: value,
          min: 1,
          max: 10,
          divisions: 9,
          activeColor: AppColors.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _StepHistory extends StatelessWidget {
  final Color textColor;
  final TextEditingController controller;

  const _StepHistory({required this.textColor, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Relevant medical history', style: AppTypography.headlineSmall(textColor)),
        const SizedBox(height: AppSpacing.xs),
        Text('Optional — e.g. existing conditions, allergies, medications.', style: AppTypography.bodyMedium(AppColors.lightTextMuted)),
        const SizedBox(height: AppSpacing.xl),
        TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(hintText: 'Type here…', alignLabelWithHint: true),
        ),
      ],
    );
  }
}

class _StepReview extends StatelessWidget {
  final Color textColor;
  final String gender;
  final String age;
  final List<String> symptoms;
  final String duration;
  final double severity;
  final String history;

  const _StepReview({
    required this.textColor,
    required this.gender,
    required this.age,
    required this.symptoms,
    required this.duration,
    required this.severity,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Review your information', style: AppTypography.headlineSmall(textColor)),
        const SizedBox(height: AppSpacing.xl),
        _ReviewRow(label: 'Age / Gender', value: '$age • $gender'),
        _ReviewRow(label: 'Symptoms', value: symptoms.isEmpty ? '-' : symptoms.join(', ')),
        _ReviewRow(label: 'Duration', value: duration),
        _ReviewRow(label: 'Severity', value: '${severity.round()} / 10'),
        _ReviewRow(label: 'History', value: history.trim().isEmpty ? 'None provided' : history),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final String label;
  final String value;
  const _ReviewRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.lightTextPrimary;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelSmall(AppColors.lightTextMuted)),
          const SizedBox(height: 2),
          Text(value, style: AppTypography.bodyLarge(textColor)),
        ],
      ),
    );
  }
}

class _RadioTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RadioTile({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.lightTextPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.lightBorder), width: selected ? 1.6 : 1),
        ),
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: selected ? AppColors.primary : AppColors.lightTextMuted),
            const SizedBox(width: AppSpacing.md),
            Text(label, style: AppTypography.bodyLarge(textColor)),
          ],
        ),
      ),
    );
  }
}
