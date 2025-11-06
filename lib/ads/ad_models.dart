/// 📢 Promotional Ad Model
library;

class PromoAd {
  final String id;
  final String title;
  final String imageUrl;
  final String targetUrl;
  final bool active;
  final int priority;

  PromoAd({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.targetUrl,
    required this.active,
    required this.priority,
  });

  factory PromoAd.fromJson(Map<String, dynamic> json) {
    return PromoAd(
      id: json['id'] as String,
      title: json['title'] as String,
      imageUrl: json['imageUrl'] as String,
      targetUrl: json['targetUrl'] as String,
      active: json['active'] as bool? ?? true,
      priority: json['priority'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imageUrl': imageUrl,
      'targetUrl': targetUrl,
      'active': active,
      'priority': priority,
    };
  }
}

