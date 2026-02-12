import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/items_service.dart';

class AppProvider with ChangeNotifier {
  // User state
  UserProfile? _userProfile;
  bool _isLoggedIn = false;
  bool _isLoading = false;

  // Items state
  List<LostItem> _allItems = [];
  List<LostItem> _nearbyItems = [];
  List<LostItem> _userItems = [];
  List<String> _categories = [];

  // Getters
  UserProfile? get userProfile => _userProfile;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  List<LostItem> get allItems => _allItems;
  List<LostItem> get nearbyItems => _nearbyItems;
  List<LostItem> get userItems => _userItems;
  List<String> get categories => _categories;

  // Filtered items
  List<LostItem> get lostItems => _allItems.where((item) => item.type == 'lost').toList();
  List<LostItem> get foundItems => _allItems.where((item) => item.type == 'found').toList();

  // AI matches (mock for now - would be implemented with real matching logic)
  List<AIMatch> get aiMatches {
    return _allItems
        .where((item) => item.type == 'found' && item.category == 'Electronics')
        .map((item) => AIMatch(
              item: item,
              confidence: 0.94,
              reason: 'Similar device type and location proximity',
            ))
        .toList();
  }

  // Initialize app
  Future<void> initialize() async {
    _setLoading(true);
    
    // Check if user is logged in
    _isLoggedIn = await AuthService.isLoggedIn();
    
    if (_isLoggedIn) {
      await _loadUserProfile();
      await loadItems();
    }
    
    await loadCategories();
    _setLoading(false);
  }

  // Authentication methods
  Future<Map<String, dynamic>> login(String username, String password) async {
    print('🔄 AppProvider.login() called');
    _setLoading(true);
    
    final result = await AuthService.login(username, password);
    print('📡 AuthService.login() result: $result');
    
    if (result['success']) {
      print('✅ Setting _isLoggedIn = true');
      _isLoggedIn = true;
      notifyListeners(); // Notify immediately after setting login state
      print('🔔 notifyListeners() called');
      await _loadUserProfile();
      await loadItems();
      print('📊 Login process complete. isLoggedIn: $_isLoggedIn');
    } else {
      print('❌ Login failed in AppProvider');
    }
    
    _setLoading(false);
    return result;
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
    String? firstName,
    String? lastName,
  }) async {
    _setLoading(true);
    
    final result = await AuthService.register(
      username: username,
      email: email,
      password: password,
      passwordConfirm: passwordConfirm,
      firstName: firstName,
      lastName: lastName,
    );
    
    if (result['success']) {
      _isLoggedIn = true;
      notifyListeners(); // Notify immediately after setting login state
      await _loadUserProfile();
      await loadItems();
    }
    
    _setLoading(false);
    return result;
  }

  Future<void> logout() async {
    await AuthService.logout();
    _isLoggedIn = false;
    _userProfile = null;
    _allItems.clear();
    _nearbyItems.clear();
    _userItems.clear();
    notifyListeners();
  }

  // Load user profile
  Future<void> _loadUserProfile() async {
    _userProfile = await AuthService.getUserProfile();
    notifyListeners();
  }

  // Items methods
  Future<void> loadItems({
    String? type,
    String? category,
    double? lat,
    double? lng,
    double? radius,
    String? search,
  }) async {
    if (!_isLoggedIn) return;
    
    _allItems = await ItemsService.getItems(
      type: type,
      category: category,
      lat: lat,
      lng: lng,
      radius: radius,
      search: search,
    );
    notifyListeners();
  }

  Future<void> loadNearbyItems(double lat, double lng, {double radius = 5.0}) async {
    if (!_isLoggedIn) return;
    
    _nearbyItems = await ItemsService.getNearbyItems(lat, lng, radius: radius);
    notifyListeners();
  }

  Future<void> loadUserItems() async {
    if (!_isLoggedIn) return;
    
    _userItems = await ItemsService.getMyItems();
    notifyListeners();
  }

  Future<Map<String, dynamic>> createItem({
    required String title,
    required String description,
    required String category,
    required String itemType,
    required double latitude,
    required double longitude,
    required String locationName,
    String? imageUrl,
    int karmaReward = 100,
    String? color,
    String? brand,
    String? size,
  }) async {
    if (!_isLoggedIn) {
      return {'success': false, 'error': 'User not logged in'};
    }

    final result = await ItemsService.createItem(
      title: title,
      description: description,
      category: category,
      itemType: itemType,
      latitude: latitude,
      longitude: longitude,
      locationName: locationName,
      imageUrl: imageUrl,
      karmaReward: karmaReward,
      color: color,
      brand: brand,
      size: size,
    );

    if (result['success']) {
      // Refresh items list
      await loadItems();
      await loadUserItems();
    }

    return result;
  }

  Future<bool> markItemResolved(String itemId) async {
    final success = await ItemsService.markItemResolved(itemId);
    if (success) {
      // Refresh items
      await loadItems();
      await loadUserItems();
    }
    return success;
  }

  Future<void> loadCategories() async {
    _categories = await ItemsService.getCategories();
    notifyListeners();
  }

  // Search items
  Future<void> searchItems(String query) async {
    await loadItems(search: query);
  }

  // Filter items by type
  Future<void> filterItemsByType(String type) async {
    await loadItems(type: type);
  }

  // Filter items by category
  Future<void> filterItemsByCategory(String category) async {
    await loadItems(category: category);
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Mock data for features not yet implemented in backend
  List<ProximityAlert> get notifications => [
    // This would come from a real notifications API
  ];

  List<ChatMessage> get chatMessages => [
    // This would come from a real chat API
  ];
}