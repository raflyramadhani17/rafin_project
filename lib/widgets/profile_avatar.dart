import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../models/profile_model.dart';

/// Pilihan warna avatar: (latar, huruf).
const List<(Color, Color)> avatarColors = [
  (AppColors.mint, AppColors.darkGreen),
  (Color(0xFFDBEAFE), Color(0xFF1E3A8A)),
  (Color(0xFFFEF3C7), Color(0xFF92400E)),
  (Color(0xFFFCE7F3), Color(0xFF9D174D)),
  (Color(0xFFEDE9FE), Color(0xFF5B21B6)),
  (Color(0xFFFFE4E6), Color(0xFF9F1239)),
];

(Color, Color) avatarColorOf(int index) =>
    avatarColors[index.clamp(0, avatarColors.length - 1)];

/// Lingkaran berisi inisial nama.
class ProfileAvatar extends StatelessWidget {
  final ProfileModel profile;
  final double radius;
  final int? colorOverride;
  final String? initialsOverride;

  const ProfileAvatar({
    super.key,
    required this.profile,
    this.radius = 24,
    this.colorOverride,
    this.initialsOverride,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = avatarColorOf(colorOverride ?? profile.avatarColor);
    return CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      child: Text(
        initialsOverride ?? profile.initials,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.75,
        ),
      ),
    );
  }
}
