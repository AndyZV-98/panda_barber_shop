class Service {
  final String id;
  final String name;
  final int durationMinutes;
  final double price;

  Service({
    required this.id,
    required this.name,
    required this.durationMinutes,
    required this.price,
  });

  factory Service.fromMap(String id, Map<String, dynamic> data) {
    return Service(
      id: id,
      name: data['name'] ?? '',
      durationMinutes: (data['durationMinutes'] ?? 30) as int,
      price: (data['price'] != null) ? (data['price'] as num).toDouble() : 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'durationMinutes': durationMinutes,
      'price': price,
    };
  }
}
