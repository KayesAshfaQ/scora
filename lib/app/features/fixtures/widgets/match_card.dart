import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/models.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/team_badge.dart';

class MatchCard extends StatelessWidget {
  final MatchModel match;
  final VoidCallback? onTap;

  const MatchCard({super.key, required this.match, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.scoraColors;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      color: colors.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Home Team
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        match.homeTeam.displayName,
                        textAlign: TextAlign.end,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TeamBadge(team: match.homeTeam, size: 28),
                  ],
                ),
              ),

              // Center Score / Status
              Container(
                width: 80,
                alignment: Alignment.center,
                child: _buildCenterStatus(colors),
              ),

              // Away Team
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    TeamBadge(team: match.awayTeam, size: 28),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        match.awayTeam.displayName,
                        textAlign: TextAlign.start,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterStatus(ScoraColors colors) {
    if (match.status.isLive) {
      final badgeLabel = match.status == MatchStatus.paused
          ? 'HT'
          : (match.minute != null ? "${match.minute}'" : 'LIVE');

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: colors.liveRed.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              badgeLabel,
              style: TextStyle(
                color: colors.liveRed,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            match.score.displayScore(isLive: true),
            style: TextStyle(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      );
    } else if (match.status.isFinished) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: colors.cardLight,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'FT',
              style: TextStyle(
                color: colors.textSecondary,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            match.score.displayScore(),
            style: TextStyle(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      );
    } else {
      final localTime = match.utcDate.toLocal();
      final timeStr = DateFormat('HH:mm').format(localTime);

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            timeStr,
            style: TextStyle(
              color: colors.accentBlue,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          if (match.status == MatchStatus.postponed)
            Text(
              'POSTP',
              style: TextStyle(
                color: colors.liveRed,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      );
    }
  }
}
