import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:math';
import 'models/article.dart';
import 'article_detail_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Roshan News Reader',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      routes: {
        '/detail': (context) {
          final article = ModalRoute.of(context)!.settings.arguments as Article;
          return ArticleDetailScreen(article: article);
        },
      },
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Article> _articles = [];
  bool _isLoading = true;
  bool _showErrorBanner = false;

  @override
  void initState() {
    super.initState();
    fetchArticles();
  }

  Future<void> fetchArticles({bool isRetry = false}) async {
    setState(() {
      _isLoading = true;
      _showErrorBanner = false;
    });

    // 2 second ka wait
    await Future.delayed(const Duration(seconds: 2));

    Random random = Random();
    // Agar Retry ho raha hai, to error nahi aayega (false)
    bool shouldFail = isRetry ? false : random.nextBool();

    if (shouldFail) {
      setState(() {
        _isLoading = false;
        _showErrorBanner = true;
      });
    } else {
      final String jsonString = await rootBundle.loadString('assets/articles.json');
      final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;

      setState(() {
        _articles = jsonList.map((item) => Article.fromJson(item as Map<String, dynamic>)).toList();
        _isLoading = false;
        _showErrorBanner = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Roshan News'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              fetchArticles();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Error Banner
          if (_showErrorBanner)
            Container(
              width: double.infinity,
              color: Colors.red,
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Failed to load articles.',
                    style: TextStyle(color: Colors.white),
                  ),
                  TextButton(
                    onPressed: () {
                      fetchArticles(isRetry: true); // Retry
                    },
                    child: const Text(
                      'Retry',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

          // 2. List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
              onRefresh: () => fetchArticles(),
              child: ListView.builder(
                itemCount: _articles.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(_articles[index].title),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/detail',
                        arguments: _articles[index],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}