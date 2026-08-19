import 'package:flutter/material.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_buttons.dart';

class BookAppointmentScreen extends StatefulWidget {
  final Doctor doctor;
  const BookAppointmentScreen({super.key, required this.doctor});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedSlot;
  bool _booking = false;

  Future<void> _confirm() async {
    if (_selectedSlot == null) return;
    setState(() => _booking = true);
    // POST /api/appointments hooked up once FastAPI backend exists (Phase 7).
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _booking = false);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Appointment Booked'),
        content: Text('Your appointment with ${widget.doctor.name} is confirmed for $_selectedSlot.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.headlineSmall?.color ?? AppColors.lightTextPrimary;
    final days = List.generate(7, (i) => DateTime.now().add(Duration(days: i)));

    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.doctor.name, style: AppTypography.headlineSmall(textColor)),
              Text(widget.doctor.specialty, style: AppTypography.bodyMedium(AppColors.lightTextMuted)),
              const SizedBox(height: AppSpacing.xl),
              Text('Select Date', style: AppTypography.titleMedium(textColor)),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: days.length,
                  separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, i) {
                    final d = days[i];
                    final selected = d.day == _selectedDate.day && d.month == _selectedDate.month;
                    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDate = d),
                      child: Container(
                        width: 56,
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : AppColors.lightSurfaceAlt,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(weekdays[d.weekday - 1], style: AppTypography.labelSmall(selected ? Colors.white : AppColors.lightTextMuted)),
                            const SizedBox(height: 4),
                            Text('${d.day}', style: AppTypography.titleMedium(selected ? Colors.white : textColor)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Select Time Slot', style: AppTypography.titleMedium(textColor)),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: widget.doctor.availableSlots.map((s) {
                  final selected = s == _selectedSlot;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedSlot = s),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.lightSurfaceAlt,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(s, style: AppTypography.bodyMedium(selected ? Colors.white : textColor)),
                    ),
                  );
                }).toList(),
              ),
              const Spacer(),
              PrimaryButton(label: 'Confirm Booking', onPressed: _selectedSlot == null ? null : _confirm, isLoading: _booking),
            ],
          ),
        ),
      ),
    );
  }
}
