import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item_model.dart';
import 'api_config.dart';
import 'auth_service.dart';

class ItemsService {
  // Get all items with optional filters
  static Future<List<LostItem>> getItems({
    String? type, // 'lost' or 'found'
    String? category,
    double? lat,
    double? lng,
    double? radius,
    String? search,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      // Build query parameters
      final queryParams = <String, String>{};
      if (type != null) queryParams['type'] = type;
      if (category != null) queryParams['category'] = category;
      if (lat != null) queryParams['lat'] = lat.toString();
      if (lng != null) queryParams['lng'] = lng.toString();
      if (radius != null) queryParams['radius'] = radius.toString();
      if (search != null) queryParams['search'] = search;

      final uri = Uri.parse(ApiConfig.itemReportsUrl).replace(
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );

      final response = await http.get(uri, headers: headers)
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> results = data['results'] ?? data;
        
        return results.map((item) => _mapToLostItem(item)).toList();
      } else if (response.statusCode == 401) {
        // Try to refresh token and retry
        if (await AuthService.refreshToken()) {
          return getItems(
            type: type,
            category: category,
            lat: lat,
            lng: lng,
            radius: radius,
            search: search,
          );
        }
      }
      return [];
    } catch (e) {
      print('Error fetching items: $e');
      return [];
    }
  }

  // Get nearby items
  static Future<List<LostItem>> getNearbyItems(double lat, double lng, {double radius = 5.0}) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final uri = Uri.parse('${ApiConfig.itemReportsUrl}nearby/').replace(
        queryParameters: {
          'lat': lat.toString(),
          'lng': lng.toString(),
          'radius': radius.toString(),
        },
      );

      final response = await http.get(uri, headers: headers)
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => _mapToLostItem(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching nearby items: $e');
      return [];
    }
  }

  // Get user's own items
  static Future<List<LostItem>> getMyItems() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final uri = Uri.parse('${ApiConfig.itemReportsUrl}my_items/');

      final response = await http.get(uri, headers: headers)
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => _mapToLostItem(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching my items: $e');
      return [];
    }
  }

  // Create new item report
  static Future<Map<String, dynamic>> createItem({
    required String title,
    required String description,
    required String category,
    required String itemType, // 'lost' or 'found'
    required double latitude,
    required double longitude,
    required String locationName,
    String? imageUrl,
    int karmaReward = 100,
    String? color,
    String? brand,
    String? size,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.post(
        Uri.parse(ApiConfig.itemReportsUrl),
        headers: headers,
        body: jsonEncode({
          'title': title,
          'description': description,
          'category': category,
          'item_type': itemType,
          'latitude': latitude,
          'longitude': longitude,
          'location_name': locationName,
          'image_url': imageUrl,
          'karma_reward': karmaReward,
          'color': color,
          'brand': brand,
          'size': size,
        }),
      ).timeout(ApiConfig.timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {
          'success': true,
          'item': _mapToLostItem(data),
        };
      } else {
        return {
          'success': false,
          'error': data.toString(),
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }

  // Mark item as resolved
  static Future<bool> markItemResolved(String itemId) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.post(
        Uri.parse('${ApiConfig.itemReportsUrl}$itemId/mark_resolved/'),
        headers: headers,
      ).timeout(ApiConfig.timeout);

      return response.statusCode == 200;
    } catch (e) {
      print('Error marking item as resolved: $e');
      return false;
    }
  }

  // Toggle favorite
  static Future<bool> toggleFavorite(String itemId) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.post(
        Uri.parse(ApiConfig.toggleFavoriteUrl),
        headers: headers,
        body: jsonEncode({'item_id': itemId}),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['favorited'] ?? false;
      }
      return false;
    } catch (e) {
      print('Error toggling favorite: $e');
      return false;
    }
  }

  // Get categories
  static Future<List<String>> getCategories() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.categoriesUrl),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<String>.from(data['categories']);
      }
      return [];
    } catch (e) {
      print('Error fetching categories: $e');
      return [];
    }
  }

  // Helper method to map API response to LostItem model
  static LostItem _mapToLostItem(Map<String, dynamic> data) {
    return LostItem(
      id: data['id'].toString(),
      type: data['item_type'] ?? 'lost',
      title: data['title'] ?? '',
      location: data['location_name'] ?? '',
      time: _formatTime(data['created_at']),
      image: data['image_url'] ?? data['image'] ?? '',
      karma: data['karma_reward'] ?? 0,
      description: data['description'] ?? '',
      top: 0.0, // These would need to be calculated based on map bounds
      left: 0.0,
      isVerified: data['is_verified'] ?? false,
      category: data['category'] ?? 'Other',
      reporterId: data['reporter_name'] ?? '',
      timestamp: DateTime.tryParse(data['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  // Helper method to format time
  static String _formatTime(String? dateTimeString) {
    if (dateTimeString == null) return 'Unknown';
    
    try {
      final dateTime = DateTime.parse(dateTimeString);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else {
        return '${difference.inDays}d ago';
      }
    } catch (e) {
      return 'Unknown';
    }
  }
}