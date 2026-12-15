class Report {
  final String id;
  final int lineId;
  final int stopId;
  final String status; // PASSAGE, COMPLET, RETARD, PANNE
  final int crowdLevel; // 1, 2 ou 3
  final DateTime createdAt;
  final String userId;

  // Champs enrichis (non stockés en DB, utiles pour l'affichage)
  final String? lineCode;
  final String? stopName;

  const Report({
    required this.id,
    required this.lineId,
    required this.stopId,
    required this.status,
    required this.crowdLevel,
    required this.createdAt,
    required this.userId,
    this.lineCode,
    this.stopName,
  });

  factory Report.fromMap(Map<String, dynamic> m) => Report(
        id: m['id'] as String,
        lineId: m['line_id'] as int,
        stopId: m['stop_id'] as int,
        status: m['status'] as String,
        crowdLevel: m['crowd_level'] as int,
        createdAt: DateTime.parse(m['created_at'] as String),
        userId: m['user_id'] as String,
        lineCode: m['line_code'] as String?,
        stopName: m['stop_name'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'line_id': lineId,
        'stop_id': stopId,
        'status': status,
        'crowd_level': crowdLevel,
        'created_at': createdAt.toUtc().toIso8601String(),
        'user_id': userId,
      };

  Report copyWith({
    String? id,
    int? lineId,
    int? stopId,
    String? status,
    int? crowdLevel,
    DateTime? createdAt,
    String? userId,
    String? lineCode,
    String? stopName,
  }) {
    return Report(
      id: id ?? this.id,
      lineId: lineId ?? this.lineId,
      stopId: stopId ?? this.stopId,
      status: status ?? this.status,
      crowdLevel: crowdLevel ?? this.crowdLevel,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
      lineCode: lineCode ?? this.lineCode,
      stopName: stopName ?? this.stopName,
    );
  }

  String get timeLabel {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
    return 'Il y a ${diff.inDays} j';
  }
}

class ReportStatus {
  static const String passage = 'PASSAGE';
  static const String complet = 'COMPLET';
  static const String retard = 'RETARD';
  static const String panne = 'PANNE';

  static const List<String> all = [passage, complet, retard, panne];

  static String label(String status) {
    switch (status) {
      case passage:
        return 'Passage';
      case complet:
        return 'Complet';
      case retard:
        return 'Retard';
      case panne:
        return 'Panne';
      default:
        return status;
    }
  }
}
