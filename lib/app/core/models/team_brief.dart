class TeamBrief {
  final int id;
  final String name;
  final String? shortName;
  final String? tla;
  final String? crest;

  const TeamBrief({
    required this.id,
    required this.name,
    this.shortName,
    this.tla,
    this.crest,
  });

  factory TeamBrief.fromJson(Map<String, dynamic> json) {
    return TeamBrief(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Unknown Team',
      shortName: json['shortName'] as String?,
      tla: json['tla'] as String?,
      crest: json['crest'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'shortName': shortName,
        'tla': tla,
        'crest': crest,
      };

  String get displayName => shortName ?? tla ?? name;

  /// Returns a 3-character uppercase badge code from `tla` or derived from `displayName`.
  String get badgeCode {
    final cleanTla = tla?.trim().toUpperCase();
    if (cleanTla != null && cleanTla.isNotEmpty) {
      return cleanTla.length > 3 ? cleanTla.substring(0, 3) : cleanTla;
    }

    final words = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'TM';
    if (words.length >= 3) {
      return (words[0][0] + words[1][0] + words[2][0]).toUpperCase();
    }
    if (words.length == 2) {
      final first = words[0];
      final second = words[1];
      if (second.length >= 2) {
        return (first[0] + second.substring(0, 2)).toUpperCase();
      }
      return (first.substring(0, first.length >= 2 ? 2 : 1) + second[0])
          .toUpperCase();
    }
    final word = words.first.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    if (word.isEmpty) return 'TM';
    return (word.length >= 3 ? word.substring(0, 3) : word).toUpperCase();
  }
}
