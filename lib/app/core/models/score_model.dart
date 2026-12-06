class ScoreTime {
  final int? home;
  final int? away;

  const ScoreTime({this.home, this.away});

  factory ScoreTime.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ScoreTime();
    return ScoreTime(
      home: (json['home'] as num?)?.toInt(),
      away: (json['away'] as num?)?.toInt(),
    );
  }

  ScoreTime copyWith({int? home, int? away}) {
    return ScoreTime(
      home: home ?? this.home,
      away: away ?? this.away,
    );
  }

  Map<String, dynamic> toJson() => {'home': home, 'away': away};
}

class ScoreModel {
  final String? winner;
  final String? duration;
  final ScoreTime fullTime;
  final ScoreTime halfTime;

  const ScoreModel({
    this.winner,
    this.duration,
    required this.fullTime,
    required this.halfTime,
  });

  factory ScoreModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ScoreModel(
        fullTime: ScoreTime(),
        halfTime: ScoreTime(),
      );
    }
    final fullTimeRaw = json['fullTime'];
    final halfTimeRaw = json['halfTime'];
    return ScoreModel(
      winner: json['winner'] as String?,
      duration: json['duration'] as String?,
      fullTime: ScoreTime.fromJson(
        fullTimeRaw is Map ? Map<String, dynamic>.from(fullTimeRaw) : null,
      ),
      halfTime: ScoreTime.fromJson(
        halfTimeRaw is Map ? Map<String, dynamic>.from(halfTimeRaw) : null,
      ),
    );
  }

  /// Parses nested `score` map (Phase 1 Firestore schema) with fallback to flat fields.
  factory ScoreModel.fromFirestore(Map<String, dynamic> json) {
    final nestedScore = json['score'];
    if (nestedScore is Map) {
      return ScoreModel.fromJson(Map<String, dynamic>.from(nestedScore));
    }

    final home = (json['homeScore'] as num?)?.toInt();
    final away = (json['awayScore'] as num?)?.toInt();
    return ScoreModel(
      winner: json['winner'] as String?,
      duration: 'REGULAR',
      fullTime: ScoreTime(home: home, away: away),
      halfTime: const ScoreTime(),
    );
  }

  ScoreModel copyWith({
    String? winner,
    String? duration,
    ScoreTime? fullTime,
    ScoreTime? halfTime,
  }) {
    return ScoreModel(
      winner: winner ?? this.winner,
      duration: duration ?? this.duration,
      fullTime: fullTime ?? this.fullTime,
      halfTime: halfTime ?? this.halfTime,
    );
  }

  Map<String, dynamic> toJson() => {
        'winner': winner,
        'duration': duration,
        'fullTime': fullTime.toJson(),
        'halfTime': halfTime.toJson(),
      };

  String displayScore({bool isLive = false}) {
    if (fullTime.home != null && fullTime.away != null) {
      return '${fullTime.home} - ${fullTime.away}';
    }
    return '- : -';
  }
}
