class ApiConfig {
  // Change this to your backend URL
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  
  // API endpoints
  static const String authEndpoint = '$baseUrl/auth';
  static const String itemsEndpoint = '$baseUrl/items';
  static const String matchingEndpoint = '$baseUrl/matching';
  
  // Auth endpoints
  static const String loginUrl = '$authEndpoint/login/';
  static const String registerUrl = '$authEndpoint/register/';
  static const String profileUrl = '$authEndpoint/profile/';
  static const String refreshTokenUrl = '$authEndpoint/token/refresh/';
  
  // Items endpoints
  static const String itemReportsUrl = '$itemsEndpoint/reports/';
  static const String categoriesUrl = '$itemsEndpoint/categories/';
  static const String favoritesUrl = '$itemsEndpoint/favorites/';
  static const String toggleFavoriteUrl = '$itemsEndpoint/favorites/toggle/';
  
  // Request timeout
  static const Duration timeout = Duration(seconds: 30);
}