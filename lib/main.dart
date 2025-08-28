import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'controllers/news_controller.dart';
import 'views/home_screen.dart';
import 'utils/styles.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeProv = ThemeProvider();
  await themeProv.loadPreferences();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => themeProv),
        ChangeNotifierProvider(create: (_) => NewsController()..initialize()),
      ],
      child: const LegendaryApp(),
    ),
  );
}

class LegendaryApp extends StatelessWidget {
  const LegendaryApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProv = context.watch<ThemeProvider>();
    final accent = themeProv.accentColor;
    final mode = themeProv.themeMode;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'News App',
      themeMode: mode,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(seedColor: accent),
        useMaterial3: true,
        textTheme: Styles.textTheme,
        scaffoldBackgroundColor: Styles.lightBg,
        appBarTheme: AppBarTheme(backgroundColor: Colors.transparent, elevation: 0, centerTitle: true),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.dark),
        useMaterial3: true,
        textTheme: Styles.textThemeDark,
        scaffoldBackgroundColor: Styles.darkBg,
        appBarTheme: AppBarTheme(backgroundColor: Colors.transparent, elevation: 0, centerTitle: true),
      ),
      home: const HomeScreen(),
    );
  }
}
