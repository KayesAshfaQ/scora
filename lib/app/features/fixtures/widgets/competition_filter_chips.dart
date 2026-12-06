import 'package:material_ui/material_ui.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_theme.dart';

class CompetitionFilterChips extends StatelessWidget {
  final List<CompetitionBrief> competitions;
  final String? selectedCode;
  final ValueChanged<String?> onSelected;

  const CompetitionFilterChips({
    super.key,
    required this.competitions,
    required this.selectedCode,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.scoraColors;

    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All'),
              selected: selectedCode == null,
              onSelected: (_) => onSelected(null),
              selectedColor: colors.accentBlue,
              backgroundColor: colors.card,
              side: BorderSide(
                color: selectedCode == null
                    ? colors.accentBlue
                    : colors.divider.withValues(alpha: 0.7),
              ),
              labelStyle: TextStyle(
                color: selectedCode == null
                    ? Colors.white
                    : colors.textSecondary,
                fontWeight:
                    selectedCode == null ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
              showCheckmark: false,
            ),
          ),
          ...competitions.map((comp) {
            final isSelected = selectedCode == comp.code;
            final flag = comp.flag ?? '';
            final label = flag.isNotEmpty ? '$flag ${comp.code}' : comp.code;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(label),
                tooltip: comp.name,
                selected: isSelected,
                onSelected: (_) => onSelected(comp.code),
                selectedColor: colors.accentBlue,
                backgroundColor: colors.card,
                side: BorderSide(
                  color: isSelected
                      ? colors.accentBlue
                      : colors.divider.withValues(alpha: 0.7),
                ),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : colors.textSecondary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
                showCheckmark: false,
              ),
            );
          }),
        ],
      ),
    );
  }
}
