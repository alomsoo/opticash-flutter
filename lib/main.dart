import 'package:flutter/material.dart';
import 'screens/grafo_screen.dart';
import 'utils/theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OptiCash Grafos',
      theme: appTheme,
      debugShowCheckedModeBanner: false,
      home: const GrafoScreen(),
      builder: (context, child) {
        return Scaffold(
          body: child,
        );
      },
    );
  }
}
