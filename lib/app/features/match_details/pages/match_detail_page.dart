import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/models/models.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/team_badge.dart';
import '../../notifications/providers/notification_provider.dart';
import '../providers/match_detail_provider.dart';

class MatchDetailPage extends StatefulWidget {
  final int matchId;

  const MatchDetailPage({super.key, required this.matchId});

  @override
  State<MatchDetailPage> createState() => _MatchDetailPageState();
}

class _MatchDetailPageState extends State<MatchDetailPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<MatchDetailProvider>().fetchMatchDetail(widget.matchId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.scoraColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Match Details'),
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, notifProvider, _) {
              final isSubscribed = notifProvider.isMatchSubscribed(
                widget.matchId,
              );
              return IconButton(
                icon: Icon(
                  isSubscribed
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_none_rounded,
                  color: isSubscribed ? colors.accentBlue : colors.textSecondary,
                ),
                tooltip: isSubscribed
                    ? 'Turn off match alerts'
                    : 'Turn on match alerts',
                onPressed: () async {
                  final enabled = await notifProvider.toggleMatchSubscription(
                    widget.matchId,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          enabled
                              ? 'Live match alerts enabled for this fixture!'
                              : 'Live match alerts turned off.',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<MatchDetailProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return Center(
              child: CircularProgressIndicator(color: colors.accentBlue),
            );
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, color: colors.liveRed, size: 48),
                    const SizedBox(height: 16),
                    Text(provider.errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          provider.fetchMatchDetail(widget.matchId),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final match = provider.match;
          if (match == null) {
            return Center(
              child: Text(
                'Match not found',
                style: TextStyle(color: colors.textSecondary),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildHeaderCard(match, colors),
                const SizedBox(height: 20),
                _buildInfoCard(match, colors),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(MatchModel match, ScoraColors colors) {
    final localTime = match.utcDate.toLocal();
    final dateStr = DateFormat('EEE, d MMM yyyy · HH:mm').format(localTime);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            match.competition.name,
            style: TextStyle(
              color: colors.accentBlue,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            dateStr,
            style: TextStyle(color: colors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: Column(
                  children: [
                    TeamBadge(team: match.homeTeam, size: 54),
                    const SizedBox(height: 10),
                    Text(
                      match.homeTeam.displayName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    if (match.status.isLive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.liveRed.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          match.status == MatchStatus.paused
                              ? 'HT'
                              : (match.minute != null
                                  ? "${match.minute}'"
                                  : 'LIVE'),
                          style: TextStyle(
                            color: colors.liveRed,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      )
                    else if (match.status.isFinished)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.cardLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'FT',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      )
                    else if (match.status == MatchStatus.postponed)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.liveRed.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'POSTP',
                          style: TextStyle(
                            color: colors.liveRed,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      match.status.isFinished || match.status.isLive
                          ? match.score.displayScore(isLive: match.status.isLive)
                          : DateFormat('HH:mm').format(localTime),
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    TeamBadge(team: match.awayTeam, size: 54),
                    const SizedBox(height: 10),
                    Text(
                      match.awayTeam.displayName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (match.score.halfTime.home != null) ...[
            const SizedBox(height: 20),
            Text(
              'Half Time: ${match.score.halfTime.home} - ${match.score.halfTime.away}',
              style: TextStyle(color: colors.textMuted, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard(MatchModel match, ScoraColors colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Match Information',
            style: TextStyle(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: colors.divider),
          if (match.venue != null) _buildInfoRow('Venue', match.venue!, colors),
          if (match.matchday != null)
            _buildInfoRow('Matchday', 'Matchday ${match.matchday}', colors),
          if (match.stage != null)
            _buildInfoRow('Stage', match.stage!.replaceAll('_', ' '), colors),
          _buildInfoRow('Status', match.status.name.toUpperCase(), colors),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, ScoraColors colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: colors.textSecondary, fontSize: 14),
          ),
          Text(
            value,
            style: TextStyle(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
