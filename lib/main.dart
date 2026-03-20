import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:a1_fakenews/news/state/news_controller.dart';
import 'package:a1_fakenews/news/view/screens/news_list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NewsController(),
      child: MaterialApp(
        title: 'FakeNews Reader',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.red,
        ),
        home: const NewsListScreen(),
      ),
    );
  }
}
