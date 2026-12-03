import 'package:material_ui/material_ui.dart';
import '../../../core/models/models.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/team_badge.dart';
import 'match_card.dart';

class CompetitionSection extends StatefulWidget {
  final CompetitionBrief competition;
  final List<MatchModel> matches;
  final ValueChanged<MatchModel>? onMatchTap;
  final VoidCallback? onHeaderTap;

  const CompetitionSection({
    super.key,
    required this.competition,
    required this.matches,
    this.onMatchTap,
    this.onHeaderTap,
  });

  @override
  State<CompetitionSection> createState() => _CompetitionSectionState();
}

class _CompetitionSectionState extends State<CompetitionSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.scoraColors;
    final groupName = widget.matches.first.group;
    final stageName = widget.matches.first.stage;

    String subtitle = '';
    if (groupName != null && groupName.isNotEmpty) {
      subtitle = groupName.replaceAll('_', ' ');
    } else if (stageName != null && stageName != 'REGULAR_SEASON') {
      subtitle = stageName.replaceAll('_', ' ');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: widget.onHeaderTap ??
                      () => setState(() => _isExpanded = !_isExpanded),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        LeagueEmblem(competition: widget.competition, size: 26),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.competition.name,
                                style: TextStyle(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              if (subtitle.isNotEmpty)
                                Text(
                                  subtitle,
                                  style: TextStyle(
                                    color: colors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: _isExpanded ? 'Collapse section' : 'Expand section',
                icon: Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: colors.textSecondary,
                  size: 22,
                ),
                onPressed: () => setState(() => _isExpanded = !_isExpanded),
              ),
            ],
          ),
        ),
        if (_isExpanded)
          ...widget.matches.map(
            (match) => MatchCard(
              key: ValueKey('match_${match.id}'),
              match: match,
              onTap: () => widget.onMatchTap?.call(match),
            ),
          ),
      ],
    );
  }
}
