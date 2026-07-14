import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Renders an SVG icon from assets/icons/. Pass [color] only for
/// single-tone UI icons meant to be tinted (home, settings, search, etc.)
/// — leave it null for multi-color assets like the logo, where tinting
/// would destroy the artwork.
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

/// Registry matching the actual files in assets/icons/.
abstract class AppIcons {
  AppIcons._();

  static const String back = 'back';
  static const String camera = 'camera';
  static const String docIcon = 'doc_icon';
  static const String done = 'done';
  static const String home = 'home';
  static const String image = 'image';
  static const String logo = 'logo';
  static const String pdf = 'pdf';
  static const String privacy = 'privacy';
  static const String rate = 'rate';
  static const String scanIcon = 'scan_icon';
  static const String search = 'search';
  static const String settings = 'settings';
  static const String text = 'text';
  static const String filter = 'filter';
}