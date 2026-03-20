import 'package:a2_fakenews/news/bloc/news_bloc.dart';
import 'package:a2_fakenews/news/bloc/news_event.dart';
import 'package:a2_fakenews/news/bloc/news_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Shows the latest UPEI articles from the shared news state.
class NewsListScreen extends StatelessWidget {
  const NewsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(
        title: const Text('UPEI News'),
        actions: [
          IconButton(
            onPressed: () => context.go('/saved'),
            icon: const Icon(Icons.bookmark),
            tooltip: 'Saved Articles',
          ),
          IconButton(
            onPressed: () {
              context.read<NewsBloc>().add(const NewsRefreshed());
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: BlocBuilder<NewsBloc, NewsState>(
        builder: (context, state) {
          if (state.status == NewsStatus.loading && state.articles.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.status == NewsStatus.failure && state.articles.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.errorMessage ?? 'Failed to load articles.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (state.articles.isEmpty) {
            return const Center(
              child: Text('No news available.'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<NewsBloc>().add(const NewsRefreshed());
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: state.articles.length,
              itemBuilder: (context, index) {
                final article = state.articles[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  child: InkWell(
                    onTap: () {
                      context.push('/article/${Uri.encodeComponent(article.id)}');
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (article.imageUrl.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                article.imageUrl,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 180,
                                    width: double.infinity,
                                    color: Colors.grey.shade300,
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.image_not_supported,
                                      size: 40,
                                    ),
                                  );
                                },
                              ),
                            )
                          else
                            Container(
                              height: 180,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.article,
                                size: 40,
                              ),
                            ),
                          const SizedBox(height: 12),
                          Text(
                            article.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: article.isRead
                                  ? FontWeight.normal
                                  : FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            article.author,
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dateFormatter.format(article.date),
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (article.isSaved)
                                const Padding(
                                  padding: EdgeInsets.only(right: 8),
                                  child: Icon(
                                    Icons.bookmark,
                                    color: Colors.amber,
                                  ),
                                ),
                              Icon(
                                article.isRead
                                    ? Icons.check_circle
                                    : Icons.fiber_new,
                                color: article.isRead
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
