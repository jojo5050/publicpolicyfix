class PostCategory {
  final String slug;
  final String label;
  final int count;

  const PostCategory({
    required this.slug,
    required this.label,
    required this.count,
  });

  factory PostCategory.fromJson(Map<String, dynamic> json) {
    return PostCategory(
      slug: (json['slug'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class PostItem {
  final int id;
  final String title;
  final String slug;
  final String category;
  final String categoryLabel;
  final String excerpt;
  final String? coverImage;
  final String country;
  final bool isFeatured;
  final String authorName;
  final String formattedDate;
  final String? webUrl;
  final String? bodyHtml;
  final String? bodyText;

  const PostItem({
    required this.id,
    required this.title,
    required this.slug,
    required this.category,
    required this.categoryLabel,
    required this.excerpt,
    this.coverImage,
    required this.country,
    required this.isFeatured,
    required this.authorName,
    required this.formattedDate,
    this.webUrl,
    this.bodyHtml,
    this.bodyText,
  });

  factory PostItem.fromJson(Map<String, dynamic> json) {
    return PostItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      categoryLabel: (json['category_label'] ?? json['category'] ?? '').toString(),
      excerpt: (json['excerpt'] ?? '').toString(),
      coverImage: json['cover_image']?.toString(),
      country: (json['country'] ?? 'Pan-African').toString(),
      isFeatured: json['is_featured'] == true,
      authorName: (json['author_name'] ?? 'PolicyFix Editorial').toString(),
      formattedDate: (json['formatted_date'] ?? '').toString(),
      webUrl: json['web_url']?.toString(),
      bodyHtml: json['body_html']?.toString(),
      bodyText: json['body_text']?.toString(),
    );
  }
}