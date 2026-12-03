import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/models/models.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/team_badge.dart';
import '../providers/standings_provider.dart';

class StandingsPage extends StatefulWidget {
  final String competitionCode;

  const StandingsPage({super.key, required this.competitionCode});

  @override
  State<StandingsPage> createState() => _StandingsPageState();
}

class _StandingsPageState extends State<StandingsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<StandingsProvider>().fetchStandings(
              widget.competitionCode,
            );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.scoraColors;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.competitionCode} Standings'),
      ),
      body: Consumer<StandingsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.standings.isEmpty) {
            return Center(
              child: CircularProgressIndicator(color: colors.accentBlue),
            );
          }

          if (provider.errorMessage != null && provider.standings.isEmpty) {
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
                      onPressed: () => provider.fetchStandings(
                        widget.competitionCode,
                        forceRefresh: true,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (provider.standings.isEmpty) {
            return Center(
              child: Text(
                'No standings available',
                style: TextStyle(color: colors.textSecondary),
              ),
            );
          }

          final totalStanding = provider.standings.firstWhere(
            (s) => s.type == 'TOTAL',
            orElse: () => provider.standings.first,
          );

          return RefreshIndicator(
            onRefresh: () => provider.fetchStandings(
              widget.competitionCode,
              forceRefresh: true,
            ),
            color: colors.accentBlue,
            backgroundColor: colors.card,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (totalStanding.group != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        totalStanding.group!.replaceAll('_', ' '),
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  _buildTable(totalStanding.table, colors),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTable(List<StandingEntry> entries, ScoraColors colors) {
    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Table(
        columnWidths: const {
          0: FixedColumnWidth(30),
          1: FlexColumnWidth(3),
          2: FixedColumnWidth(30),
          3: FixedColumnWidth(30),
          4: FixedColumnWidth(30),
          5: FixedColumnWidth(30),
          6: FixedColumnWidth(36),
          7: FixedColumnWidth(36),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.divider)),
            ),
            children: const [
              _HeaderCell('#'),
              _HeaderCell('Team', align: Alignment.centerLeft),
              _HeaderCell('P'),
              _HeaderCell('W'),
              _HeaderCell('D'),
              _HeaderCell('L'),
              _HeaderCell('GD'),
              _HeaderCell('Pts', isBold: true),
            ],
          ),
          ...entries.map((entry) {
            return TableRow(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: colors.cardLight, width: 0.5),
                ),
              ),
              children: [
                _DataCell('${entry.position}', isMuted: true),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      TeamBadge(team: entry.team, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          entry.team.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _DataCell('${entry.playedGames}'),
                _DataCell('${entry.won}'),
                _DataCell('${entry.draw}'),
                _DataCell('${entry.lost}'),
                _DataCell('${entry.goalDifference}'),
                _DataCell('${entry.points}', isBold: true),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final Alignment align;
  final bool isBold;

  const _HeaderCell(
    this.text, {
    this.align = Alignment.center,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.scoraColors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      alignment: align,
      child: Text(
        text,
        style: TextStyle(
          color: isBold ? colors.textPrimary : colors.textSecondary,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  final String text;
  final bool isMuted;
  final bool isBold;

  const _DataCell(
    this.text, {
    this.isMuted = false,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.scoraColors;
    return Container(
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          color: isBold
              ? colors.accentBlue
              : (isMuted ? colors.textMuted : colors.textPrimary),
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
        ),
      ),
    );
  }
}
