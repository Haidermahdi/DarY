class Plan {
  final String id;
  final String name;
  final double price;
  final int durationDays;
  final List<String> perks;

  Plan({
    required this.id,
    required this.name,
    required this.price,
    required this.durationDays,
    this.perks = const [],
  });

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      durationDays: json['durationDays'] as int,
      perks: List<String>.from(json['perks'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'durationDays': durationDays,
      'perks': perks,
    };
  }

  Plan copyWith({
    String? id,
    String? name,
    double? price,
    int? durationDays,
    List<String>? perks,
  }) {
    return Plan(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      durationDays: durationDays ?? this.durationDays,
      perks: perks ?? this.perks,
    );
  }
}

