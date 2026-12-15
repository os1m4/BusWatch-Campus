class BusStop {
  final int id;
  final int lineId;
  final String name;
  final int stopOrder;
  final int minsFromPrev;

  const BusStop({
    required this.id,
    required this.lineId,
    required this.name,
    required this.stopOrder,
    required this.minsFromPrev,
  });

  factory BusStop.fromMap(Map<String, dynamic> m) => BusStop(
        id: m['id'] as int,
        lineId: m['line_id'] as int,
        name: m['name'] as String,
        stopOrder: m['stop_order'] as int,
        minsFromPrev: m['mins_from_prev'] as int,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'line_id': lineId,
        'name': name,
        'stop_order': stopOrder,
        'mins_from_prev': minsFromPrev,
      };
}
