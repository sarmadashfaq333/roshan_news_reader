import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:math';
import 'package:provider/provider.dart'; // Naya import
import 'models/article.dart';
import 'article_detail_screen.dart';
class ThemeNotifier extends ChangeNotifier {
  bool isDark = false;

  void toggleTheme() {
    isDark = !isDark;
    notifyListeners();
  }
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeNotifier(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);
    return MaterialApp(
      title: 'Roshan News Reader',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      themeMode: themeNotifier.isDark ? ThemeMode.dark : ThemeMode.light,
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

    await Future.delayed(const Duration(seconds: 2));

    Random random = Random();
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
    final themeNotifier = Provider.of<ThemeNotifier>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Roshan News'),
        actions: [
          // Switch (Sun/Moon)
          Switch(
            value: themeNotifier.isDark,
            onChanged: (value) {
              themeNotifier.toggleTheme();
            },
          ),
          // Refresh Button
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
                      fetchArticles(isRetry: true);
                    },
                    child: const Text(
                      'Retry',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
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