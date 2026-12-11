class PromotionModel {
  const PromotionModel({
    required this.id,
    required this.image,
    this.linkUrl,
    this.endsAt,
  });

  final int id;
  final String image;
  final String? linkUrl;
  final DateTime? endsAt;

  factory PromotionModel.fromJson(Map<String, dynamic> json) {
    return PromotionModel(
      id: json['id'] as int,
      image: json['image'] as String,
      linkUrl: json['link_url'] as String?,
      endsAt: json['ends_at'] != null
          ? DateTime.parse(json['ends_at'] as String)
          : null,
    );
  }
}
