
class BusLine {
  final int? id;
  final String name;
  final String startPoint;
  final String endPoint;

  const BusLine({
    this.id,
    required this.name,
    required this.startPoint,
    required this.endPoint,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'start_point': startPoint,
      'end_point': endPoint,
    };
  }

  factory BusLine.fromMap(Map<String, dynamic> map) {
    return BusLine(
      id: map['id'] as int?,
      name: map['name'] as String,
      startPoint: map['start_point'] as String,
      endPoint: map['end_point'] as String,
    );
  }
}

