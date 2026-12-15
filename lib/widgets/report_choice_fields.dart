import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Four statuses, as a two-by-two grid of selectable tiles.
class StatusSelector extends StatelessWidget {
  const StatusSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  static const List<({String value, String label, IconData icon, Color color})>
  _options = [
    (
      value: 'PASSAGE',
      label: 'En passage',
      icon: Icons.check_circle_outline,
      color: Colors.green,
    ),
    (
      value: 'COMPLET',
      label: 'Complet',
      icon: Icons.people_alt_rounded,
      color: Colors.orange,
    ),
    (
      value: 'RETARD',
      label: 'En retard',
      icon: Icons.access_time_rounded,
      color: Colors.deepOrange,
    ),
    (
      value: 'PANNE',
      label: 'En panne',
      icon: Icons.warning_amber_rounded,
      color: Colors.red,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _tile(_options[0]),
            const SizedBox(width: 12),
            _tile(_options[1]),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _tile(_options[2]),
            const SizedBox(width: 12),
            _tile(_options[3]),
          ],
        ),
      ],
    );
  }

  Widget _tile(
    ({String value, String label, IconData icon, Color color}) option,
  ) {
    final bool isSelected = selected == option.value;

    return Expanded(
      child: InkWell(
        onTap: () => onSelected(option.value),
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? option.color.withValues(alpha: 0.09)
                : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected ? option.color : Colors.grey.shade200,
              width: isSelected ? 1.6 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(option.icon, color: option.color, size: 25),
              const SizedBox(height: 9),
              Text(
                option.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? option.color : AppColors.navy,
                ),
              ),
              const SizedBox(height: 7),
              Icon(
                isSelected ? Icons.check_circle : Icons.circle_outlined,
                size: 16,
                color: isSelected ? option.color : Colors.grey.shade300,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Three crowd levels, side by side.
class CrowdSelector extends StatelessWidget {
  const CrowdSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final int selected;
  final ValueChanged<int> onSelected;

  static const List<({int value, String label, String hint, IconData icon})>
  _options = [
    (
      value: 1,
      label: 'Faible',
      hint: 'Peu de monde',
      icon: Icons.person_outline,
    ),
    (value: 2, label: 'Moyenne', hint: 'Modéré', icon: Icons.people_outline),
    (
      value: 3,
      label: 'Élevée',
      hint: 'Très rempli',
      icon: Icons.groups_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < _options.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: _tile(_options[i])),
        ],
      ],
    );
  }

  Widget _tile(({int value, String label, String hint, IconData icon}) option) {
    final bool isSelected = selected == option.value;

    return InkWell(
      onTap: () => onSelected(option.value),
      borderRadius: BorderRadius.circular(15),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryBlue.withValues(alpha: 0.09)
              : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : Colors.grey.shade200,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              option.icon,
              color: isSelected ? AppColors.primaryBlue : Colors.grey.shade500,
              size: 26,
            ),
            const SizedBox(height: 9),
            Text(
              option.label,
              style: const TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              option.hint,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 10),
            ),
            const SizedBox(height: 8),
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              size: 16,
              color: isSelected ? AppColors.primaryBlue : Colors.grey.shade300,
            ),
          ],
        ),
      ),
    );
  }
}
