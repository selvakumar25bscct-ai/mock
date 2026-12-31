import 'package:material_ui/material_ui.dart';

/// Centralized design tokens for colors, spacing, and corner radii.
abstract final class AppTokens {
  // Brand & semantic colors
  static const Color brandTeal = Color(0xFF0D7A85);
  static const Color brandMint = Color(0xFF2EC4B6);
  static const Color brandCoral = Color(0xFFFF7F50);

  static const Color lightBackground = Color(0xFFF4F8F8);
  static const Color darkBackground = Color(0xFF0E1516);

  // Spacing scale (dp)
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 24;
  static const double spaceXxl = 32;

  // Corner radii (dp)
  static const double radiusSm = 12;
  static const double radiusMd = 18;
  static const double radiusLg = 24;
}
