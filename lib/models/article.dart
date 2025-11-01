class Article {
  final int id;
  final String title;
  final String summary;
  final String url;
  final String imageUrl;
  final DateTime publishedAt;

  const Article({
    required this.id,
    required this.title,
    required this.summary,
    required this.url,
    required this.imageUrl,
    required this.publishedAt,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    // Ambil dan bersihkan URL
    String rawUrl = (json['url'] ?? '').toString().trim();

    // Tambahkan "https://" jika belum ada
    if (rawUrl.isNotEmpty &&
        !rawUrl.startsWith('http://') &&
        !rawUrl.startsWith('https://')) {
      rawUrl = 'https://$rawUrl';
    }

    // Validasi agar tidak null atau aneh
    final safeUrl = rawUrl.isEmpty ? '' : rawUrl;

    // Parsing tanggal dengan fallback ke sekarang
    final String dateString =
        (json['published_at'] ?? json['publishedAt'] ?? '').toString();
    final DateTime parsedDate = DateTime.tryParse(dateString) ?? DateTime.now();

    // Ambil gambar dari dua kemungkinan key
    final String image = (json['image_url'] ?? json['imageUrl'] ?? '')
        .toString()
        .trim();

    return Article(
      id: (json['id'] is int)
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      title: (json['title'] ?? '').toString().trim(),
      summary: (json['summary'] ?? '').toString().trim(),
      url: safeUrl,
      imageUrl: image,
      publishedAt: parsedDate,
    );
  }

  /// Convert kembali ke JSON (jika kamu perlu save ke lokal/DB)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'url': url,
      'image_url': imageUrl,
      'published_at': publishedAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Article(id: $id, title: $title, url: $url)';
  }
}
