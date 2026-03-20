import 'package:a2_fakenews/news/bloc/news_event.dart';
import 'package:a2_fakenews/news/bloc/news_state.dart';
import 'package:a2_fakenews/news/repository/news_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Coordinates article loading, read state, and saved state.
class NewsBloc extends Bloc<NewsEvent, NewsState> {
  final NewsRepository repository;

  NewsBloc({required this.repository}) : super(const NewsState()) {
    on<NewsStarted>(_onStarted);
    on<NewsRefreshed>(_onRefreshed);
    on<NewsArticleOpened>(_onArticleOpened);
    on<NewsArticleSaveToggled>(_onArticleSaveToggled);
  }

  Future<void> _onStarted(
      NewsStarted event,
      Emitter<NewsState> emit,
      ) async {
    emit(state.copyWith(status: NewsStatus.loading, errorMessage: null));

    try {
      final articles = await repository.loadArticles();
      emit(
        state.copyWith(
          status: NewsStatus.success,
          articles: articles,
          savedArticles: repository.getSavedArticles(),
          errorMessage: null,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: NewsStatus.failure,
          errorMessage: 'Failed to load news.',
        ),
      );
    }
  }

  Future<void> _onRefreshed(
      NewsRefreshed event,
      Emitter<NewsState> emit,
      ) async {
    emit(state.copyWith(status: NewsStatus.loading, errorMessage: null));

    try {
      final articles = await repository.loadArticles(forceRefresh: true);
      emit(
        state.copyWith(
          status: NewsStatus.success,
          articles: articles,
          savedArticles: repository.getSavedArticles(),
          errorMessage: null,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: NewsStatus.failure,
          errorMessage: 'Failed to refresh news.',
        ),
      );
    }
  }

  Future<void> _onArticleOpened(
      NewsArticleOpened event,
      Emitter<NewsState> emit,
      ) async {
    final articles = await repository.markAsRead(event.articleId);
    emit(
      state.copyWith(
        status: NewsStatus.success,
        articles: articles,
        savedArticles: repository.getSavedArticles(),
      ),
    );
  }

  Future<void> _onArticleSaveToggled(
      NewsArticleSaveToggled event,
      Emitter<NewsState> emit,
      ) async {
    final articles = await repository.toggleSaved(event.articleId);
    emit(
      state.copyWith(
        status: NewsStatus.success,
        articles: articles,
        savedArticles: repository.getSavedArticles(),
      ),
    );
  }
}
