import 'dart:convert';
import 'dart:io';
import '../models/article.dart';

class ApiService {
  static const String baseUrl = 'https://api.spaceflightnewsapi.net/v4/articles/';

  Future<List<Article>> fetchArticles({String query = ''}) async {
    final url = query.isEmpty ? baseUrl : '$baseUrl?search=$query';
    try {
      final uri = Uri.parse(url);
      final client = HttpClient();
      final req = await client.getUrl(uri);
      final resp = await req.close();
      if (resp.statusCode == HttpStatus.ok) {
        final body = await resp.transform(utf8.decoder).join();
        final data = jsonDecode(body);
        final List results = data['results'] ?? [];
        return results.map((e) => Article.fromJson(e)).toList();
      }
      throw Exception('Gagal memuat berita: ${resp.statusCode}');
    } catch (e) {
      throw Exception('Gagal memuat berita: $e');
    }
  }
}
