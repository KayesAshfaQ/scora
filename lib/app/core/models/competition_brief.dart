class CompetitionBrief {
  final int id;
  final String name;
  final String code;
  final String? type;
  final String? emblem;
  final String? country;
  final String? flag;
  final int? sortOrder;

  const CompetitionBrief({
    required this.id,
    required this.name,
    required this.code,
    this.type,
    this.emblem,
    this.country,
    this.flag,
    this.sortOrder,
  });

  factory CompetitionBrief.fromJson(Map<String, dynamic> json) {
    return CompetitionBrief(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'League',
      code: json['code'] as String? ?? 'UNK',
      type: json['type'] as String?,
      emblem: json['emblem'] as String?,
      country: json['country'] as String?,
      flag: json['flag'] as String?,
      sortOrder: (json['sortOrder'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'type': type,
        'emblem': emblem,
        if (country != null) 'country': country,
        if (flag != null) 'flag': flag,
        if (sortOrder != null) 'sortOrder': sortOrder,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompetitionBrief &&
          runtimeType == other.runtimeType &&
          code == other.code;

  @override
  int get hashCode => code.hashCode;
}
