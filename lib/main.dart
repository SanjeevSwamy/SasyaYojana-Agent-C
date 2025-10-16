import 'package:farmy/splash_screen.dart';
import 'package:flutter/cupertino.dart';

void main() {
  runApp(const FarMyApp());
}

class FarMyApp extends StatelessWidget {
  const FarMyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      title: 'FarMy 🌾',
      theme: const CupertinoThemeData(
        primaryColor: Color(0xFF007AFF),
        brightness: Brightness.light,
        scaffoldBackgroundColor: CupertinoColors.systemGroupedBackground,
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
