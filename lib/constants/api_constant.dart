class ApiConstant {
  // Base URL Backend Laravel & Public API
  static const String baseUrlLaravel = 'http://127.0.0.1:8000/api';
  static const String publicApiUrl = 'https://www.themealdb.com/api/json/v1/1';

  // Auth Endpoints
  static const String registerEndpoint = '$baseUrlLaravel/register';
  static const String loginEndpoint = '$baseUrlLaravel/login';
  static const String logoutEndpoint = '$baseUrlLaravel/logout';

  // Seafood, Image Proxy & Planner Endpoints
  static const String externalSeafoodEndpoint = '$baseUrlLaravel/external-seafood';
  static const String mealImageProxyEndpoint = '$baseUrlLaravel/meal-image';
  static const String restaurantsEndpoint = '$baseUrlLaravel/restaurants';
  static const String plannersEndpoint = '$baseUrlLaravel/planners';

  // Helper Endpoint Dinamis
  static String restaurantById(int id) => '$restaurantsEndpoint/$id';
  static String plannerById(int id) => '$plannersEndpoint/$id';
}