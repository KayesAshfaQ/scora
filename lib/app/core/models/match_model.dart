import 'competition_brief.dart';
import 'score_model.dart';
import 'team_brief.dart';

enum MatchStatus {
  scheduled,
  timed,
  inPlay,
  paused,
  extraTime,
  penaltyShootout,
  finished,
  suspended,
  postponed,
  cancelled;

  static MatchStatus fromString(String? statusStr) {
    switch (statusStr?.toUpperCase()) {
      case 'IN_PLAY':
      case 'INPLAY':
        return MatchStatus.inPlay;
      case 'PAUSED':
        return MatchStatus.paused;
      case 'EXTRA_TIME':
      case 'EXTRATIME':
        return MatchStatus.extraTime;
      case 'PENALTY_SHOOTOUT':
      case 'PENALTYSHOOTOUT':
        return MatchStatus.penaltyShootout;
      case 'FINISHED':
        return MatchStatus.finished;
      case 'TIMED':
        return MatchStatus.timed;
      case 'POSTPONED':
        return MatchStatus.postponed;
      case 'SUSPENDED':
        return MatchStatus.suspended;
      case 'CANCELLED':
        return MatchStatus.cancelled;
      default:
        return MatchStatus.scheduled;
    }
  }

  String toApiString() {
    switch (this) {
      case MatchStatus.scheduled:
        return 'SCHEDULED';
      case MatchStatus.timed:
        return 'TIMED';
      case MatchStatus.inPlay:
        return 'IN_PLAY';
      case MatchStatus.paused:
        return 'PAUSED';
      case MatchStatus.extraTime:
        return 'EXTRA_TIME';
      case MatchStatus.penaltyShootout:
        return 'PENALTY_SHOOTOUT';
      case MatchStatus.finished:
        return 'FINISHED';
      case MatchStatus.suspended:
        return 'SUSPENDED';
      case MatchStatus.postponed:
        return 'POSTPONED';
      case MatchStatus.cancelled:
        return 'CANCELLED';
    }
  }

  bool get isLive =>
      this == MatchStatus.inPlay ||
      this == MatchStatus.paused ||
      this == MatchStatus.extraTime ||
      this == MatchStatus.penaltyShootout;

  bool get isFinished => this == MatchStatus.finished;
}

class MatchModel {
  final int id;
  final CompetitionBrief competition;
  final DateTime utcDate;
  final MatchStatus status;
  final int? minute;
  final int? matchday;
  final String? stage;
  final String? group;
  final String? venue;
  final TeamBrief homeTeam;
  final TeamBrief awayTeam;
  final ScoreModel score;

  const MatchModel({
    required this.id,
    required this.competition,
    required this.utcDate,
    required this.status,
    this.minute,
    this.matchday,
    this.stage,
    this.group,
    this.venue,
    required this.homeTeam,
    required this.awayTeam,
    required this.score,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    final compRaw = json['competition'];
    final homeRaw = json['homeTeam'];
    final awayRaw = json['awayTeam'];
    final scoreRaw = json['score'];

    return MatchModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      competition: CompetitionBrief.fromJson(
        compRaw is Map ? Map<String, dynamic>.from(compRaw) : {},
      ),
      utcDate: _parseDateTime(json['utcDate']),
      status: MatchStatus.fromString(json['status'] as String?),
      minute: (json['minute'] as num?)?.toInt(),
      matchday: (json['matchday'] as num?)?.toInt(),
      stage: json['stage'] as String?,
      group: json['group'] as String?,
      venue: json['venue'] as String?,
      homeTeam: TeamBrief.fromJson(
        homeRaw is Map ? Map<String, dynamic>.from(homeRaw) : {},
      ),
      awayTeam: TeamBrief.fromJson(
        awayRaw is Map ? Map<String, dynamic>.from(awayRaw) : {},
      ),
      score: ScoreModel.fromJson(
        scoreRaw is Map ? Map<String, dynamic>.from(scoreRaw) : null,
      ),
    );
  }

  /// Parses nested Firestore `matches/{id}` documents (and tolerates legacy flat fields).
  factory MatchModel.fromFirestore(Map<String, dynamic> json) {
    if (json['competition'] is Map &&
        json['homeTeam'] is Map &&
        json['awayTeam'] is Map) {
      return MatchModel.fromJson(json);
    }

    return MatchModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      competition: CompetitionBrief(
        id: (json['competitionId'] as num?)?.toInt() ?? 0,
        name: json['competitionName'] as String? ?? 'League',
        code: json['competitionCode'] as String? ?? 'UNK',
        type: json['competitionType'] as String?,
        emblem: json['competitionEmblem'] as String?,
      ),
      utcDate: _parseDateTime(json['utcDate']),
      status: MatchStatus.fromString(json['status'] as String?),
      minute: (json['minute'] as num?)?.toInt(),
      matchday: (json['matchday'] as num?)?.toInt(),
      stage: json['stage'] as String?,
      group: json['group'] as String?,
      venue: json['venue'] as String?,
      homeTeam: TeamBrief(
        id: (json['homeTeamId'] as num?)?.toInt() ?? 0,
        name: json['homeTeamName'] as String? ?? 'Home',
        shortName: json['homeTeamShortName'] as String?,
        tla: json['homeTeamTla'] as String?,
        crest: json['homeTeamCrest'] as String?,
      ),
      awayTeam: TeamBrief(
        id: (json['awayTeamId'] as num?)?.toInt() ?? 0,
        name: json['awayTeamName'] as String? ?? 'Away',
        shortName: json['awayTeamShortName'] as String?,
        tla: json['awayTeamTla'] as String?,
        crest: json['awayTeamCrest'] as String?,
      ),
      score: ScoreModel.fromFirestore(json),
    );
  }

  MatchModel copyWith({
    int? id,
    CompetitionBrief? competition,
    DateTime? utcDate,
    MatchStatus? status,
    int? minute,
    int? matchday,
    String? stage,
    String? group,
    String? venue,
    TeamBrief? homeTeam,
    TeamBrief? awayTeam,
    ScoreModel? score,
  }) {
    return MatchModel(
      id: id ?? this.id,
      competition: competition ?? this.competition,
      utcDate: utcDate ?? this.utcDate,
      status: status ?? this.status,
      minute: minute ?? this.minute,
      matchday: matchday ?? this.matchday,
      stage: stage ?? this.stage,
      group: group ?? this.group,
      venue: venue ?? this.venue,
      homeTeam: homeTeam ?? this.homeTeam,
      awayTeam: awayTeam ?? this.awayTeam,
      score: score ?? this.score,
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now().toUtc();
    if (value is DateTime) return value.toUtc();
    try {
      final dynamic dynamicVal = value;
      if (dynamicVal.toDate is Function) {
        return (dynamicVal.toDate() as DateTime).toUtc();
      }
    } catch (_) {}
    if (value is String) {
      return (DateTime.tryParse(value) ?? DateTime.now()).toUtc();
    }
    return DateTime.now().toUtc();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'competition': competition.toJson(),
        'utcDate': utcDate.toUtc().toIso8601String(),
        'status': status.toApiString(),
        'minute': minute,
        'matchday': matchday,
        'stage': stage,
        'group': group,
        'venue': venue,
        'homeTeam': homeTeam.toJson(),
        'awayTeam': awayTeam.toJson(),
        'score': score.toJson(),
      };
}
