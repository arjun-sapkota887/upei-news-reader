import 'package:a2_fakenews/news/model/article.dart';
import 'package:a2_fakenews/news/bloc/news_bloc.dart';
import 'package:a2_fakenews/news/bloc/news_event.dart';
import 'package:a2_fakenews/news/bloc/news_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Shows one article and lets the user save it for offline reading.
class NewsDetailsScreen extends StatefulWidget {
  final String articleId;

  const NewsDetailsScreen({
    super.key,
    required this.articleId,
  });

  @override
  State<NewsDetailsScreen> createState() => _NewsDetailsScreenState();
}

class _NewsDetailsScreenState extends State<NewsDetailsScreen> {
  /// Marks the article as read after the screen is created.
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<NewsBloc>().add(NewsArticleOpened(widget.articleId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Article Details'),
      ),
      body: BlocBuilder<NewsBloc, NewsState>(
        builder: (context, state) {
          Article? article;
          for (final item in state.articles) {
            if (item.id == widget.articleId) {
              article = item;
              break;
            }
          }

          if (article == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'This article could not be found.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final currentArticle = article;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (currentArticle.imageUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      currentArticle.imageUrl,
                      width: double.infinity,
                      height: 220,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 220,
                          width: double.infinity,
                          color: Colors.grey.shade300,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 48,
                          ),
                        );
                      },
                    ),
                  )
                else
                  Container(
                    height: 220,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.article,
                      size: 48,
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  currentArticle.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'By ${currentArticle.author}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 6),
                Text(
                  dateFormatter.format(currentArticle.date),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    context.read<NewsBloc>().add(
                      NewsArticleSaveToggled(currentArticle.id),
                    );
                  },
                  icon: Icon(
                    currentArticle.isSaved
                        ? Icons.bookmark_remove
                        : Icons.bookmark_add,
                  ),
                  label: Text(
                    currentArticle.isSaved
                        ? 'Remove from Saved'
                        : 'Save for Offline',
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  currentArticle.body.isNotEmpty
                      ? currentArticle.body
                      : 'No article content available.',
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
