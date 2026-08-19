import 'package:flutter/material.dart';
import '../../core/data/dummy_data.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_states.dart';
import '../../core/widgets/domain_widgets.dart';
import 'doctor_detail_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openDoctor(Doctor d) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: d)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointments'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.lightTextMuted,
          indicatorColor: AppColors.primary,
          tabs: const [Tab(text: 'Find Doctors'), Tab(text: 'My Appointments')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _DoctorList(onOpen: _openDoctor),
          _MyAppointments(),
        ],
      ),
    );
  }
}

class _DoctorList extends StatelessWidget {
  final ValueChanged<Doctor> onOpen;
  const _DoctorList({required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final doctors = DummyData.doctors;
    if (doctors.isEmpty) {
      return const Center(child: EmptyState(icon: Icons.medical_services_outlined, title: 'No doctors found', message: 'Try again later.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: doctors.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, i) {
        final d = doctors[i];
        return DoctorCard(
          name: d.name,
          specialty: d.specialty,
          rating: d.rating,
          nextSlot: d.availableSlots.first,
          onTap: () => onOpen(d),
        );
      },
    );
  }
}

class _MyAppointments extends StatelessWidget {
  const _MyAppointments();

  String _formatDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year} • ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final appointments = DummyData.appointments;
    if (appointments.isEmpty) {
      return const Center(child: EmptyState(icon: Icons.event_busy_outlined, title: 'No appointments yet', message: 'Book a doctor to see it here.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: appointments.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, i) {
        final a = appointments[i];
        return AppointmentCard(
          doctorName: a.doctor.name,
          specialty: a.doctor.specialty,
          dateTime: _formatDate(a.dateTime),
          status: a.status,
          onTap: () {},
        );
      },
    );
  }
}
