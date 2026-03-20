import 'package:a2_fakenews/news/model/article.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;
import 'package:webfeed/webfeed.dart';

import 'news_gen.dart';

/// Fetches real UPEI news articles from the RSS feed.
class UPEINewsSource implements NewsSourcer {
  static const String _rssUrl = 'https://www.upei.ca/feeds/news.rss';

  final http.Client client;

  /// Creates a UPEI news source with an optional injected HTTP client.
  UPEINewsSource({http.Client? client}) : client = client ?? http.Client();

  /// Retrieves articles from the UPEI RSS feed.
  @override
  Future<List<Article>> getNews() async {
    final response = await client.get(Uri.parse(_rssUrl));

    if (response.statusCode != 200) {
      throw Exception('Failed to load UPEI RSS feed');
    }

    final feed = RssFeed.parse(response.body);
    final items = feed.items ?? <RssItem>[];

    final articles = <Article>[];

    for (final item in items) {
      final link = item.link?.trim() ?? '';
      final title = item.title?.trim() ?? 'Untitled Article';
      final description = _stripHtml(item.description ?? '');
      final author = item.dc?.creator?.trim().isNotEmpty == true
          ? item.dc!.creator!.trim()
          : 'UPEI';
      final date = item.pubDate ?? DateTime.now();
      final imageUrl = link.isNotEmpty ? await _fetchImageUrl(link) : '';

      articles.add(
        Article(
          id: link,
          title: title,
          body: description,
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

  /// Removes HTML tags from RSS description content.
  String _stripHtml(String html) {
    if (html.trim().isEmpty) {
      return '';
    }

    final document = html_parser.parse(html);
    return html_parser
        .parse(document.body?.text)
        .documentElement
        ?.text
        ?.trim() ??
        '';
  }

  /// Fetches the article page and extracts the main image URL.
  Future<String> _fetchImageUrl(String link) async {
    try {
      final response = await client.get(Uri.parse(link));

      if (response.statusCode != 200) {
        return '';
      }

      final document = html_parser.parse(response.body);

      final mediaLandscape = document
          .getElementsByClassName('medialandscape')
          .cast<dom.Element?>()
          .firstWhere(
            (element) => element != null,
        orElse: () => null,
      );

      final imageElement = mediaLandscape?.querySelector('img');
      final mediaImage = imageElement?.attributes['src']?.trim() ?? '';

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

      return '';
    } catch (_) {
      return '';
    }
  }

  /// Converts relative image URLs into absolute URLs.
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
