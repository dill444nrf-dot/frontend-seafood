import 'package:flutter/material.dart';
import 'routes/app_routing.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Perencana Seafood',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF196472)),
        useMaterial3: true,
      ),
      initialRoute: AppRouting.splash,
      routes: AppRouting.routes,
      onGenerateRoute: AppRouting.onGenerateRoute,
    );
  }
}