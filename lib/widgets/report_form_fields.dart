import 'package:material_ui/material_ui.dart';

import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../theme/app_colors.dart';

/// Heading used inside the report form.
class FormSectionTitle extends StatelessWidget {
  const FormSectionTitle({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primaryBlue.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: AppColors.primaryBlue, size: 23),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Vertical list of bus lines with a single selection.
class LineSelector extends StatelessWidget {
  const LineSelector({
    super.key,
    required this.lines,
    required this.selectedId,
    required this.onSelected,
  });

  final List<BusLine> lines;
  final int? selectedId;
  final ValueChanged<BusLine> onSelected;

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) {
      return Text(
        'Aucune ligne disponible.',
        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      );
    }

    return Column(
      children: [
        for (final BusLine line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _LineTile(
              line: line,
              selected: line.id == selectedId,
              onTap: () => onSelected(line),
            ),
          ),
      ],
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({
    required this.line,
    required this.selected,
    required this.onTap,
  });

  final BusLine line;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = colorFromHex(line.colorHex);

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? color : Colors.grey.shade200,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                line.code,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                line.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? color : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical list of stops for the selected line.
class StopSelector extends StatelessWidget {
  const StopSelector({
    super.key,
    required this.stops,
    required this.selectedId,
    required this.onSelected,
  });

  final List<BusStop> stops;
  final int? selectedId;
  final ValueChanged<BusStop> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final BusStop stop in stops)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onSelected(stop),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: selectedId == stop.id
                      ? AppColors.primaryBlue.withValues(alpha: 0.08)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selectedId == stop.id
                        ? AppColors.primaryBlue
                        : Colors.grey.shade200,
                    width: selectedId == stop.id ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: selectedId == stop.id
                          ? AppColors.primaryBlue
                          : Colors.grey,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        stop.name,
                        style: TextStyle(
                          color: AppColors.navy,
                          fontSize: 14,
                          fontWeight: selectedId == stop.id
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(
                      selectedId == stop.id
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: selectedId == stop.id
                          ? AppColors.primaryBlue
                          : Colors.grey.shade400,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
