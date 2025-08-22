import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopping_list_app/theme_provider.dart';
import 'package:shopping_list_app/pages/splash_page.dart';
import 'package:shopping_list_app/pages/home_page.dart';
import 'package:shopping_list_app/pages/settings_page.dart';
import 'package:shopping_list_app/pages/categories_page.dart';
import 'package:shopping_list_app/pages/about_page.dart';
import 'package:shopping_list_app/pages/stats_page.dart';

void main() {
  runApp(const ShoppingListApp());
}

/// ریشه اپلیکیشن، تنظیم Provider برای تم
class ShoppingListApp extends StatelessWidget {
  const ShoppingListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (_, theme, __) => MaterialApp(
          title: 'ShoppingList',
          theme: theme.lightTheme,
          darkTheme: theme.darkTheme,
          themeMode: theme.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          initialRoute: '/',
          routes: {
            '/': (_) => const SplashPage(),
            '/home': (_) => const HomePage(),
            '/settings': (_) => const SettingsPage(),
            '/categories': (_) => const CategoriesPage(),
            '/about': (_) => const AboutPage(),
            '/stats': (_) => const StatsPage(),
          },
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}