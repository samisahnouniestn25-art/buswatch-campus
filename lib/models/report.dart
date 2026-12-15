
class Report {
  final int? id;
  final int lineId;
  final int stopId;
  final String status;
  final int crowdLevel;
  final DateTime reportedAt;

  const Report({
    this.id,
    required this.lineId,
    required this.stopId,
    required this.status,
    required this.crowdLevel,
    required this.reportedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'line_id': lineId,
      'stop_id': stopId,
      'status': status,
      'crowd_level': crowdLevel,
      'reported_at': reportedAt.toIso8601String(),
    };
  }

  factory Report.fromMap(Map<String, dynamic> map) {
    return Report(
      id: map['id'] as int?,
      lineId: map['line_id'] as int,
      stopId: map['stop_id'] as int,
      status: map['status'] as String,
      crowdLevel: map['crowd_level'] as int,
      reportedAt: DateTime.parse(map['reported_at'] as String),
    );
  }
}
