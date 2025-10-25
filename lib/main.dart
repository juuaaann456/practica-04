import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:widgetapp_220083/theme/app_theme.dart';
import 'package:widgetapp_220083/presentation/providers/discover_provider.dart';
import 'package:widgetapp_220083/presentation/screens/discover/discover_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DiscoverProvider()..loadNextPage()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme(selectedColor: 3).getTheme(),
        home: const DiscoverScreen(),
      ),
    );
  }
}