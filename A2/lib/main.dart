import 'package:a2_fakenews/news/bloc/news_bloc.dart';
import 'package:a2_fakenews/news/bloc/news_event.dart';
import 'package:a2_fakenews/news/repository/news_repository.dart';
import 'package:a2_fakenews/news/model/fetcher/upei_news_source.dart';
import 'package:a2_fakenews/news/view/screens/news_details_screen.dart';
import 'package:a2_fakenews/news/view/screens/news_list_screen.dart';
import 'package:a2_fakenews/news/view/screens/saved_news_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Starts Hive, creates the repository, and launches the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  final readBox = await Hive.openBox('read_articles');
  final savedBox = await Hive.openBox('saved_articles');

  final repository = NewsRepository(
    source: UPEINewsSource(),
    readBox: readBox,
    savedBox: savedBox,
  );

  runApp(MyApp(repository: repository));
}

/// Root widget that provides routing and BLoC state.
class MyApp extends StatelessWidget {
  final NewsRepository repository;

  MyApp({super.key, required this.repository});

  late final GoRouter _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const NewsListScreen(),
      ),
      GoRoute(
        path: '/saved',
        builder: (context, state) => const SavedNewsScreen(),
      ),
      GoRoute(
        path: '/article/:id',
        builder: (context, state) {
          final articleId = Uri.decodeComponent(
            state.pathParameters['id'] ?? '',
          );
          return NewsDetailsScreen(articleId: articleId);
        },
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NewsBloc(repository: repository)..add(const NewsStarted()),
      child: MaterialApp.router(
        title: 'UPEI News Reader',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
          useMaterial3: true,
        ),
        routerConfig: _router,
      ),
    );
  }
}
