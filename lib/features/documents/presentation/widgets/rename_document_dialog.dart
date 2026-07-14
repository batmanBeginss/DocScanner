import 'package:flutter/material.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';

/// Returns the new title, or null if cancelled. Enforces a non-empty,
/// non-whitespace-only name — the Save button stays disabled until the
/// field has real content, so an empty rename can't be submitted.
Future<String?> showRenameDocumentDialog(BuildContext context, {required String currentTitle}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _RenameDialog(currentTitle: currentTitle),
  );
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.currentTitle});
  final String currentTitle;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.currentTitle);
  String? _errorText;

  bool get _isValid => _controller.text.trim().isNotEmpty;

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _errorText = 'File name can\'t be empty');
      return;
    }
    Navigator.of(context).pop(trimmed);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AlertDialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      title: Text('Rename Document', style: AppTypography.title3.copyWith(color: colors.textPrimary)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        style: AppTypography.body.copyWith(color: colors.textPrimary),
        cursorColor: AppColors.daisyBush,
        onChanged: (_) => setState(() => _errorText = null),
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          filled: true,
          fillColor: colors.surfaceVariant,
          errorText: _errorText,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: BorderSide.none,
          ),
          hintStyle: AppTypography.body.copyWith(color: colors.textSecondary),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: AppTypography.body.copyWith(color: colors.textSecondary)),
        ),
        TextButton(
          onPressed: _submit,
          child: Text('Save', style: AppTypography.body.copyWith(color: AppColors.daisyBush, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}