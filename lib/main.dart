import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'providers/user_data_provider.dart';
import 'screens/auth/login_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => UserDataProvider()),
      ],
      child: const MakeMeFitApp(),
    ),
  );
}

class MakeMeFitApp extends StatelessWidget {
  const MakeMeFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return MaterialApp(
      title: 'Make Me Fit',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.currentTheme,
      home: const LoginScreen(),
    );
  }
}
