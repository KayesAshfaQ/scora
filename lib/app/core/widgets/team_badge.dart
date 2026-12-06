import 'package:material_ui/material_ui.dart';
import '../constants/competition_constants.dart';
import '../models/models.dart';

import '../theme/app_theme.dart';

/// Offline monogram shield badge for football clubs.
class TeamBadge extends StatelessWidget {
  final TeamBrief team;
  final double size;

  const TeamBadge({
    super.key,
    required this.team,
    this.size = 28,
  });

  static const Map<String, Color> _clubColors = {
    'ARS': Color(0xFFEF0107),
    'MCI': Color(0xFF6CABDD),
    'LIV': Color(0xFFC8102E),
    'CHE': Color(0xFF034694),
    'MUN': Color(0xFFDA291C),
    'TOT': Color(0xFF132257),
    'NEW': Color(0xFF241F20),
    'AVL': Color(0xFF670E36),
    'BHA': Color(0xFF0057B8),
    'WHU': Color(0xFF7A263A),
    'RMA': Color(0xFF1E3A8A),
    'BAR': Color(0xFFA50044),
    'ATM': Color(0xFFCB3524),
    'SEV': Color(0xFFD40E14),
    'RSO': Color(0xFF0067B1),
    'VIL': Color(0xFFE5B80B),
    'BAY': Color(0xFFDC052D),
    'BVB': Color(0xFFD99B00),
    'LEV': Color(0xFFE32221),
    'RBL': Color(0xFFDD0741),
    'INT': Color(0xFF010E80),
    'ACM': Color(0xFFFB090B),
    'JUV': Color(0xFF1F2937),
    'NAP': Color(0xFF12A0D7),
    'ROM': Color(0xFF8E1F2F),
    'PSG': Color(0xFF004170),
    'OM': Color(0xFF2FAEE0),
    'LYO': Color(0xFF14387F),
    'ASM': Color(0xFFE51B22),
    'AJA': Color(0xFFD2122E),
    'PSV': Color(0xFFED1C24),
    'FEY': Color(0xFFCC0000),
    'BEN': Color(0xFFE81C23),
    'POR': Color(0xFF003893),
    'SCP': Color(0xFF008057),
  };

  static const List<Color> _fallbackPalette = [
    Color(0xFF2563EB),
    Color(0xFF059669),
    Color(0xFFD97706),
    Color(0xFF7C3AED),
    Color(0xFFDB2777),
    Color(0xFF0891B2),
    Color(0xFFDC2626),
    Color(0xFF4F46E5),
  ];

  Color _resolveColor() {
    final code = team.badgeCode;
    final clubColor = _clubColors[code];
    if (clubColor != null) return clubColor;

    final seed = team.id != 0 ? team.id : team.name.hashCode;
    return _fallbackPalette[seed.abs() % _fallbackPalette.length];
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = _resolveColor();
    final code = team.badgeCode;
    final fontSize = (size * 0.34).clamp(8.5, 16.0);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            badgeColor,
            Color.lerp(badgeColor, Colors.black, 0.28)!,
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.25),
          width: size >= 40 ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: badgeColor.withValues(alpha: 0.25),
            blurRadius: size >= 40 ? 8 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        code,
        maxLines: 1,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
    );
  }
}

/// Offline badge for competition headers using local flag/trophy metadata.
class LeagueEmblem extends StatelessWidget {
  final CompetitionBrief competition;
  final double size;

  const LeagueEmblem({
    super.key,
    required this.competition,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.scoraColors;
    final flag =
        competition.flag ??
        CompetitionConstants.freeCompetitions[competition.code]?['flag'];

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.accentBlue.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: colors.accentBlue.withValues(alpha: 0.25),
        ),
      ),
      child: flag != null && flag.isNotEmpty
          ? Text(
              flag,
              style: TextStyle(fontSize: size * 0.56),
            )
          : Icon(
              Icons.emoji_events_rounded,
              size: size * 0.58,
              color: colors.accentBlue,
            ),
    );
  }
}
