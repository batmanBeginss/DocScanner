import 'package:flutter/material.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../icons/app_icon.dart';
import '../../theme/app_typography.dart';

/// Text field styled after the "card" input from Components.png — label
/// above, rounded field below. Fully theme-reactive: dark surface + white
/// text in dark mode, light surface + dark text in light mode.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.isPassword = false,
    this.keyboardType,
    this.onChanged,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final bool isPassword;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTypography.footnote.copyWith(color: colors.textSecondary)),
        const SizedBox(height: AppSpacing.xs),
        Container(
          height: AppSizes.inputField,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: widget.errorText != null ? Border.all(color: AppColors.error, width: 1.5) : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  obscureText: widget.isPassword && _obscure,
                  keyboardType: widget.keyboardType,
                  onChanged: widget.onChanged,
                  style: AppTypography.body.copyWith(color: colors.textPrimary),
                  cursorColor: AppColors.daisyBush,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    hintText: widget.hintText ?? 'Enter your ${widget.label.toLowerCase()}',
                    hintStyle: AppTypography.body.copyWith(color: colors.textSecondary),
                  ),
                ),
              ),
              if (widget.isPassword)
                GestureDetector(
                  onTap: () => setState(() => _obscure = !_obscure),
                  child: Icon(
                    _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: AppSizes.iconMd,
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(widget.errorText!, style: AppTypography.caption1.copyWith(color: AppColors.error)),
        ],
      ],
    );
  }
}

/// A 6-digit OTP input, theme-reactive.
class AppOtpField extends StatefulWidget {
  const AppOtpField({super.key, this.length = 6, required this.onCompleted});

  final int length;
  final ValueChanged<String> onCompleted;

  @override
  State<AppOtpField> createState() => _AppOtpFieldState();
}

class _AppOtpFieldState extends State<AppOtpField> {
  late final List<TextEditingController> _controllers = List.generate(widget.length, (_) => TextEditingController());
  late final List<FocusNode> _nodes = List.generate(widget.length, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _onChanged(int index, String value) {
    if (value.isNotEmpty && index < widget.length - 1) {
      _nodes[index + 1].requestFocus();
    }
    final code = _controllers.map((c) => c.text).join();
    if (code.length == widget.length) {
      widget.onCompleted(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(color: colors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(widget.length, (index) {
          return SizedBox(
            width: AppSizes.otpBox * 0.7,
            height: AppSizes.otpBox,
            child: TextField(
              controller: _controllers[index],
              focusNode: _nodes[index],
              maxLength: 1,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: AppTypography.headline.copyWith(color: colors.textPrimary),
              decoration: const InputDecoration(counterText: '', border: InputBorder.none),
              onChanged: (v) => _onChanged(index, v),
            ),
          );
        }),
      ),
    );
  }
}

/// Search field, theme-reactive surface/border/text — but the leading and
/// trailing icons render in their own native SVG colors (no colorFilter
/// tint applied), since they're multi-color assets and forcing a
/// single-tone theme color onto them would flatten the artwork.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    this.hintText = 'Search your Document',
    this.onFilterTap,
  });

  final TextEditingController controller;
  final String hintText;
  final VoidCallback? onFilterTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: AppSizes.inputField,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          AppIcon(AppIcons.search, size: AppSizes.iconMd, color: colors.textSecondary),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: TextField(
              controller: controller,
              style: AppTypography.body.copyWith(color: colors.textPrimary),
              cursorColor: AppColors.daisyBush,
              decoration: InputDecoration(
                border: InputBorder.none,
                isCollapsed: true,
                hintText: hintText,
                hintStyle: AppTypography.body.copyWith(color: colors.textSecondary),
              ),
            ),
          ),
          if (onFilterTap != null) ...[
            const SizedBox(width: AppSpacing.xs),
            GestureDetector(
              onTap: onFilterTap,
              behavior: HitTestBehavior.opaque,
              child: AppIcon(AppIcons.filter, size: AppSizes.iconMd, color: colors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}