import 'package:flutter/material.dart';
import '../models/seafood_model.dart';
import '../pages/home_page.dart';
import '../pages/login_page.dart';
import '../pages/meal_detail_page.dart';
import '../pages/planner_detail_page.dart';
import '../pages/splash_page.dart';

class AppRouting {
  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String mealDetail = '/meal-detail';
  static const String plannerDetail = '/planner-detail';

  static Map<String, WidgetBuilder> get routes => {
        splash: (context) => const SplashPage(),
        login: (context) => const LoginPage(),
        home: (context) => const HomePage(),
      };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == mealDetail) {
      final meal = settings.arguments as MealItem;
      return MaterialPageRoute(
        builder: (context) => MealDetailPage(meal: meal),
      );
    }
    if (settings.name == plannerDetail) {
      final planner = settings.arguments as SeafoodPlannerModel;
      return MaterialPageRoute(
        builder: (context) => PlannerDetailPage(planner: planner),
      );
    }
    return null;
  }
}