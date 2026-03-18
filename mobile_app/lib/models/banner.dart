class AppBanner {
  final String id;
  final String title;
  final String imageUrl;
  final String? link;
  final bool isActive;

  AppBanner({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.link,
    required this.isActive,
  });

  factory AppBanner.fromJson(Map<String, dynamic> json) {
    return AppBanner(
      id: json['id'],
      title: json['title'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      link: json['link'],
      isActive: json['isActive'] ?? false,
    );
  }
}
