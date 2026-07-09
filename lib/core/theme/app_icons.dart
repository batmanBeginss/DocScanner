import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';


/// Central place to render an SVG icon from assets/icons/, with sensible
/// defaults (size, color tinting via ColorFilter) so every icon in the app
/// is sized and colored consistently instead of each call site repeating
/// SvgPicture boilerplate.
///
/// Usage: AppIcon(AppIcons.home, size: 24, color: AppColors.white)
class AppIcon extends StatelessWidget {
  const AppIcon(
      this.assetName, {
        super.key,
        this.size = 24,
        this.color,
      });

  /// Name without extension or folder, e.g. 'home' for assets/icons/home.svg
  final String assetName;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/$assetName.svg',
      width: size,
      height: size,
      colorFilter: color != null ? ColorFilter.mode(color!, BlendMode.srcIn) : null,
    );
  }
}

/// Registry of icon asset names used across the app. Add a constant here
/// for each SVG you drop into assets/icons/ — keeps call sites from typing
/// raw strings and typo-ing a filename.
///
/// NOTE: these files don't exist yet — add the actual .svg files to
/// assets/icons/ with these exact names, or update the strings below to
/// match whatever your design export is actually named.
abstract class AppIcons {
  AppIcons._();

  static const String home = 'home';
  static const String scan = 'scan';
  static const String documents = 'documents';
  static const String settings = 'settings';
  static const String flash = 'flash';
  static const String flashOff = 'flash_off';
  static const String share = 'share';
  static const String edit = 'edit';
  static const String delete = 'delete';
  static const String back = 'back';
  static const String close = 'close';
  static const String pdf = 'file_pdf';
  static const String image = 'file_image';
  static const String doc = 'file_doc';
  static const String checkCircle = 'check_circle';
  static const String qrCode = 'qr_code';
  static const String copyLink = 'copy_link';
}