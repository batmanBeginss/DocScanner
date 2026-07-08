import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../providers/export_provider.dart';
import 'export_success_screen.dart';
import '../../../documents/domain/entities/export_format.dart';

class NameFileScreen extends StatefulWidget {
  const NameFileScreen({super.key});

  @override
  State<NameFileScreen> createState() => _NameFileScreenState();
}

class _NameFileScreenState extends State<NameFileScreen> {
  final _controller = TextEditingController();
  bool _isSaving = false;

  Future<void> _save() async {
    final provider = context.read<ExportProvider>();
    provider.setFileName(_controller.text);

    setState(() => _isSaving = true);
    await provider.export();
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (provider.status == ExportStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Something went wrong'), backgroundColor: AppColors.black),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: const ExportSuccessScreen(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(backgroundColor: AppColors.black, foregroundColor: AppColors.white, elevation: 0),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(Icons.description_outlined, color: AppColors.white, size: 32),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Name File', style: AppTypography.title2.copyWith(color: AppColors.white)),
                const SizedBox(height: AppSpacing.md),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    style: AppTypography.body.copyWith(color: AppColors.white),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter your name file',
                      hintStyle: AppTypography.body.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: 'Save', isLoading: _isSaving, onPressed: _isSaving ? null : _save),
              ],
            ),
          ),
          if (_isSaving)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.6),
                child: Center(
                  child: Consumer<ExportProvider>(
                    builder: (context, provider, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: AppColors.daisyBush),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          provider.format == ExportFormat.text ? 'Extracting text…' : 'Saving…',
                          style: AppTypography.body.copyWith(color: AppColors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}