import 'package:flutter/material.dart';

import 'models/item_coleccion.dart';
import 'pages/about_page.dart';
import 'pages/api_explorer_page.dart';
import 'pages/collection_page.dart';
import 'pages/detail_page.dart';
import 'pages/form_page.dart';
import 'pages/home_page.dart';
import 'services/mongo_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MongoDatabase.connect();
  runApp(const MediaExplorerApp());
}

class MediaExplorerApp extends StatelessWidget {
  const MediaExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xff2563eb),
      brightness: Brightness.light,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MediaExplorer CRUD',
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xfff8fafc),
        appBarTheme: AppBarTheme(
          centerTitle: false,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
        ),
        cardTheme: CardThemeData(
          elevation: 1,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      routes: {
        HomePage.routeName: (_) => const HomePage(),
        CollectionPage.routeName: (_) => const CollectionPage(),
        ApiExplorerPage.routeName: (_) => const ApiExplorerPage(),
        AboutPage.routeName: (_) => const AboutPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == FormPage.routeName) {
          return MaterialPageRoute<ItemColeccion>(
            builder: (_) =>
                FormPage(item: settings.arguments as ItemColeccion?),
          );
        }

        if (settings.name == DetailPage.routeName) {
          return MaterialPageRoute<bool>(
            builder: (_) =>
                DetailPage(item: settings.arguments! as ItemColeccion),
          );
        }

        return null;
      },
      initialRoute: HomePage.routeName,
    );
  }
}
