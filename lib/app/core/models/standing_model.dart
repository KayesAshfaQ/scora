import 'team_brief.dart';

class StandingEntry {
  final int position;
  final TeamBrief team;
  final int playedGames;
  final String? form;
  final int won;
  final int draw;
  final int lost;
  final int points;
  final int goalsFor;
  final int goalsAgainst;
  final int goalDifference;

  const StandingEntry({
    required this.position,
    required this.team,
    required this.playedGames,
    this.form,
    required this.won,
    required this.draw,
    required this.lost,
    required this.points,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.goalDifference,
  });

  factory StandingEntry.fromJson(Map<String, dynamic> json) {
    final teamRaw = json['team'];
    return StandingEntry(
      position: (json['position'] as num?)?.toInt() ?? 0,
      team: TeamBrief.fromJson(
        teamRaw is Map ? Map<String, dynamic>.from(teamRaw) : {},
      ),
      playedGames: (json['playedGames'] as num?)?.toInt() ?? 0,
      form: json['form'] as String?,
      won: (json['won'] as num?)?.toInt() ?? 0,
      draw: (json['draw'] as num?)?.toInt() ?? 0,
      lost: (json['lost'] as num?)?.toInt() ?? 0,
      points: (json['points'] as num?)?.toInt() ?? 0,
      goalsFor: (json['goalsFor'] as num?)?.toInt() ?? 0,
      goalsAgainst: (json['goalsAgainst'] as num?)?.toInt() ?? 0,
      goalDifference: (json['goalDifference'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'position': position,
        'team': team.toJson(),
        'playedGames': playedGames,
        'form': form,
        'won': won,
        'draw': draw,
        'lost': lost,
        'points': points,
        'goalsFor': goalsFor,
        'goalsAgainst': goalsAgainst,
        'goalDifference': goalDifference,
      };
}

class StandingTable {
  final String stage;
  final String type;
  final String? group;
  final List<StandingEntry> table;

  const StandingTable({
    required this.stage,
    required this.type,
    this.group,
    required this.table,
  });

  factory StandingTable.fromJson(Map<String, dynamic> json) {
    final rawRows = json['table'] as List<dynamic>?;
    return StandingTable(
      stage: json['stage'] as String? ?? 'REGULAR_SEASON',
      type: json['type'] as String? ?? 'TOTAL',
      group: json['group'] as String?,
      table: rawRows
              ?.whereType<Map>()
              .map((e) => StandingEntry.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          [],
    );
  }

  /// Parses the `tables` array stored on a Firestore `standings/{code}` document.
  static List<StandingTable> listFromFirestore(Map<String, dynamic>? data) {
    if (data == null) return const [];
    final rawTables = data['tables'] as List<dynamic>?;
    if (rawTables == null) return const [];
    return rawTables
        .whereType<Map>()
        .map((e) => StandingTable.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Map<String, dynamic> toJson() => {
        'stage': stage,
        'type': type,
        'group': group,
        'table': table.map((e) => e.toJson()).toList(),
      };
}
