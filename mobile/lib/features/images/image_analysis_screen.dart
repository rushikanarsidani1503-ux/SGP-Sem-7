import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/domain_widgets.dart';
import '../../core/widgets/medical_disclaimer.dart';

class ImageAnalysisScreen extends StatefulWidget {
  const ImageAnalysisScreen({super.key});

  @override
  State<ImageAnalysisScreen> createState() => _ImageAnalysisScreenState();
}

class _ImageAnalysisScreenState extends State<ImageAnalysisScreen> {
  File? _image;
  bool _analyzing = false;
  final _picker = ImagePicker();

  Future<void> _pick(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 90);
    if (picked != null) {
      setState(() => _image = File(picked.path));
    }
  }

  Future<void> _analyze() async {
    setState(() => _analyzing = true);
    // TensorFlow/PyTorch inference + Grad-CAM wired up in Phase 5 & 6.
    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    setState(() => _analyzing = false);
    Navigator.of(context).pushNamed(AppRoutes.imageResult);
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.headlineSmall?.color ?? AppColors.lightTextPrimary;
    return Scaffold(
      appBar: AppBar(title: const Text('Image Analysis')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('Chest X-Ray Analysis', style: AppTypography.headlineSmall(textColor)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Upload a chest X-ray image to screen for a Normal vs Pneumonia pattern using AI.',
              style: AppTypography.bodyMedium(AppColors.lightTextMuted),
            ),
            const SizedBox(height: AppSpacing.xl),
            ImageUploadCard(
              imageFile: _image,
              onPickGallery: () => _pick(ImageSource.gallery),
              onPickCamera: () => _pick(ImageSource.camera),
              onRemove: () => setState(() => _image = null),
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Analyze Image',
              icon: Icons.auto_awesome,
              isLoading: _analyzing,
              onPressed: _image == null ? null : _analyze,
            ),
            const SizedBox(height: AppSpacing.xl),
            const MedicalDisclaimer(),
          ],
        ),
      ),
    );
  }
}
