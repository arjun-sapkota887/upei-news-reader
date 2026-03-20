import 'package:a2_fakenews/news/model/fetcher/upei_news_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('UPEINewsSource', () {
    test('returns parsed articles and extracts image from article HTML', () async {
      final client = MockClient((request) async {
        if (request.url.toString() == 'https://www.upei.ca/feeds/news.rss') {
          return http.Response(_rssFeedXml, 200);
        }

        if (request.url.toString() == 'https://www.upei.ca/article-1') {
          return http.Response(_articleHtmlWithMediaLandscape, 200);
        }

        return http.Response('', 404);
      });

      final source = UPEINewsSource(client: client);
      final articles = await source.getNews();

      expect(articles, hasLength(1));
      expect(articles.first.id, 'https://www.upei.ca/article-1');
      expect(articles.first.title, 'Sample Title');
      expect(articles.first.author, 'Sample Author');
      expect(articles.first.body, 'Sample description');
      expect(
        articles.first.imageUrl,
        'https://www.upei.ca/sites/default/files/sample.jpg',
      );
    });

    test('throws when the RSS request fails', () async {
      final client = MockClient((request) async {
        return http.Response('Server error', 500);
      });

      final source = UPEINewsSource(client: client);

      expect(source.getNews(), throwsException);
    });

    test('uses fallback values when optional fields are missing', () async {
      final client = MockClient((request) async {
        if (request.url.toString() == 'https://www.upei.ca/feeds/news.rss') {
          return http.Response(_rssFeedWithMissingFieldsXml, 200);
        }

        if (request.url.toString() == 'https://www.upei.ca/article-2') {
          return http.Response(_articleHtmlWithOgImage, 200);
        }

        return http.Response('', 404);
      });

      final source = UPEINewsSource(client: client);
      final articles = await source.getNews();

      expect(articles, hasLength(1));
      expect(articles.first.title, 'Untitled Article');
      expect(articles.first.author, 'UPEI News');
      expect(articles.first.body, 'No article summary available.');
      expect(
        articles.first.imageUrl,
        'https://www.upei.ca/images/og-image.jpg',
      );
    });

    test('returns an empty image when no image can be extracted', () async {
      final client = MockClient((request) async {
        if (request.url.toString() == 'https://www.upei.ca/feeds/news.rss') {
          return http.Response(_rssFeedWithoutImageXml, 200);
        }

        if (request.url.toString() == 'https://www.upei.ca/article-3') {
          return http.Response(_articleHtmlWithoutImage, 200);
        }

        return http.Response('', 404);
      });

      final source = UPEINewsSource(client: client);
      final articles = await source.getNews();

      expect(articles, hasLength(1));
      expect(articles.first.imageUrl, '');
    });
  });
}

const String _rssFeedXml = '''
<?xml version="1.0" encoding="UTF-8" ?>
<rss version="2.0" xmlns:dc="http://purl.org/dc/elements/1.1/">
  <channel>
    <title>UPEI News</title>
    <item>
      <title>Sample Title</title>
      <description><![CDATA[<p>Sample description</p>]]></description>
      <dc:creator>Sample Author</dc:creator>
      <pubDate>Wed, 20 Mar 2024 10:00:00 GMT</pubDate>
      <link>https://www.upei.ca/article-1</link>
    </item>
  </channel>
</rss>
''';

const String _rssFeedWithMissingFieldsXml = '''
<?xml version="1.0" encoding="UTF-8" ?>
<rss version="2.0">
  <channel>
    <title>UPEI News</title>
    <item>
      <title>   </title>
      <description><![CDATA[]]></description>
      <pubDate>Wed, 20 Mar 2024 10:00:00 GMT</pubDate>
      <link>https://www.upei.ca/article-2</link>
    </item>
  </channel>
</rss>
''';

const String _articleHtmlWithMediaLandscape = '''
<html>
  <body>
    <div class="medialandscape">
      <img src="/sites/default/files/sample.jpg" />
    </div>
  </body>
</html>
''';

const String _articleHtmlWithOgImage = '''
<html>
  <head>
    <meta property="og:image" content="/images/og-image.jpg" />
  </head>
  <body></body>
</html>
''';

const String _rssFeedWithoutImageXml = '''
<?xml version="1.0" encoding="UTF-8" ?>
<rss version="2.0">
  <channel>
    <title>UPEI News</title>
    <item>
      <title>No Image Article</title>
      <description><![CDATA[<p>No image here</p>]]></description>
      <pubDate>Wed, 20 Mar 2024 10:00:00 GMT</pubDate>
      <link>https://www.upei.ca/article-3</link>
    </item>
  </channel>
</rss>
''';

const String _articleHtmlWithoutImage = '''
<html>
  <body>
    <p>No image tags here.</p>
  </body>
</html>
''';
