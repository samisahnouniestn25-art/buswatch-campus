import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Crowd level (1 to 3) rendered as filled people icons plus its French label.
class CrowdChip extends StatelessWidget {
  const CrowdChip({super.key, required this.level, this.showLabel = true});

  final int level;
  final bool showLabel;

  static String labelFor(int level) {
    switch (level) {
      case 1:
        return 'Faible';
      case 2:
        return 'Moyenne';
      case 3:
        return 'Élevée';
      default:
        return 'Inconnue';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < 3; i++)
          Icon(
            i < level ? Icons.person : Icons.person_outline,
            size: 15,
            color: i < level ? AppColors.primaryBlue : Colors.grey.shade400,
          ),
        if (showLabel) ...[
          const SizedBox(width: 6),
          Text(
            labelFor(level),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ],
      ],
    );
  }
}
