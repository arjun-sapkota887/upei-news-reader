import 'package:a2_fakenews/news/model/article.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;
import 'package:webfeed/webfeed.dart';

import 'news_gen.dart';

/// Fetches real UPEI news articles from the RSS feed.
class UPEINewsSource implements NewsSourcer {
  static const String _rssUrl = 'https://www.upei.ca/feeds/news.rss';
  static const String _defaultAuthor = 'UPEI News';
  static const String _defaultBody = 'No article summary available.';
  static const String _defaultImage = '';

  final http.Client client;

  /// Creates a source with an injectable HTTP client for testing.
  UPEINewsSource({http.Client? client}) : client = client ?? http.Client();

  /// Fetches the RSS feed and converts each item into an article.
  @override
  Future<List<Article>> getNews() async {
    final response = await client.get(Uri.parse(_rssUrl));

    if (response.statusCode != 200) {
      throw Exception('Failed to load UPEI RSS feed.');
    }

    final feed = RssFeed.parse(response.body);
    final items = feed.items ?? <RssItem>[];

    final articles = <Article>[];

    for (final item in items) {
      final link = item.link?.trim() ?? '';
      final title = _normalizeText(item.title, fallback: 'Untitled Article');
      final body = _stripHtml(item.description ?? '');
      final author = _normalizeText(
        item.dc?.creator,
        fallback: _defaultAuthor,
      );
      final date = item.pubDate ?? DateTime.now();
      final imageUrl = link.isNotEmpty ? await _fetchImageUrl(link) : _defaultImage;

      articles.add(
        Article(
          id: link,
          title: title,
          body: body.isNotEmpty ? body : _defaultBody,
          author: author,
          date: date,
          imageUrl: imageUrl,
          link: link,
          isRead: false,
          isSaved: false,
        ),
      );
    }

    articles.sort((a, b) => b.date.compareTo(a.date));
    return articles;
  }

  /// Strips HTML tags from article summaries.
  String _stripHtml(String html) {
    if (html.trim().isEmpty) {
      return '';
    }

    final document = html_parser.parse(html);
    return document.body?.text.trim() ?? '';
  }

  /// Normalizes blank text values and replaces them with a fallback.
  String _normalizeText(String? value, {required String fallback}) {
    final normalized = value?.trim() ?? '';
    return normalized.isNotEmpty ? normalized : fallback;
  }

  /// Fetches the article page and extracts the image URL.
  Future<String> _fetchImageUrl(String link) async {
    try {
      final response = await client.get(Uri.parse(link));

      if (response.statusCode != 200) {
        return _defaultImage;
      }

      final document = html_parser.parse(response.body);

      final mediaLandscape = document
          .getElementsByClassName('medialandscape')
          .cast<dom.Element?>()
          .firstWhere(
            (element) => element != null,
        orElse: () => null,
      );

      final mediaImage = mediaLandscape
          ?.querySelector('img')
          ?.attributes['src']
          ?.trim() ??
          '';

      if (mediaImage.isNotEmpty) {
        return _normalizeImageUrl(mediaImage);
      }

      final ogImage = document
          .querySelector('meta[property="og:image"]')
          ?.attributes['content']
          ?.trim() ??
          '';

      if (ogImage.isNotEmpty) {
        return _normalizeImageUrl(ogImage);
      }

      return _defaultImage;
    } catch (_) {
      return _defaultImage;
    }
  }

  /// Converts relative image URLs into absolute UPEI URLs.
  String _normalizeImageUrl(String imageUrl) {
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return imageUrl;
    }

    if (imageUrl.startsWith('/')) {
      return 'https://www.upei.ca$imageUrl';
    }

    return 'https://www.upei.ca/$imageUrl';
  }
}
