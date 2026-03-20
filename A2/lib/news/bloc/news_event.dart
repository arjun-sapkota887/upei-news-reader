import 'package:equatable/equatable.dart';

/// Base class for all news events.
abstract class NewsEvent extends Equatable {
  const NewsEvent();

  @override
  List<Object?> get props => [];
}

/// Loads articles when the app starts.
class NewsStarted extends NewsEvent {
  const NewsStarted();
}

/// Refreshes the remote article feed.
class NewsRefreshed extends NewsEvent {
  const NewsRefreshed();
}

/// Marks an article as read when opened.
class NewsArticleOpened extends NewsEvent {
  final String articleId;

  const NewsArticleOpened(this.articleId);

  @override
  List<Object?> get props => [articleId];
}

/// Toggles whether an article is saved for offline reading.
class NewsArticleSaveToggled extends NewsEvent {
  final String articleId;

  const NewsArticleSaveToggled(this.articleId);

  @override
  List<Object?> get props => [articleId];
}
