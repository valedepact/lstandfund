import 'package:flutter/material.dart';
import 'dart:ui';
import 'models/item_model.dart';
import 'models/user_model.dart';
import 'data/app_data.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/inbox_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/report_screen.dart';

void main() {
  runApp(const ReuniteApp());
}

class ReuniteApp extends StatelessWidget {
  const ReuniteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reunite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          primary: const Color(0xFF4F46E5),
          surface: const Color(0xFFF8FAFC),
        ),
        fontFamily: 'Roboto',
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  UserProfile? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // Simulate checking for saved login state
    await Future.delayed(const Duration(seconds: 2));
    
    // For demo purposes, start with no user (show auth screen)
    // In a real app, you'd check SharedPreferences or secure storage
    setState(() {
      _currentUser = null; // Set to null to show auth screen
      _isLoading = false;
    });
  }

  void _handleLogin(UserProfile user) {
    setState(() {
      _currentUser = user;
    });
  }

  void _handleLogout() {
    setState(() {
      _currentUser = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SplashScreen();
    }

    if (_currentUser == null) {
      return AuthScreen(onLogin: _handleLogin);
    }

    return MainShell(
      currentUser: _currentUser!,
      onLogout: _handleLogout,
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shield_outlined, size: 80, color: Colors.white),
              SizedBox(height: 24),
              Text(
                "REUNITE",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -1,
                ),
              ),
              Text(
                "SAFE COMMUNITY",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 40),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final UserProfile currentUser;
  final VoidCallback onLogout;
  
  const MainShell({
    super.key, 
    required this.currentUser,
    required this.onLogout,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  LostItem? _selectedItem;
  late UserProfile _userProfile;
  bool _isPatrolActive = false;

  @override
  void initState() {
    super.initState();
    _userProfile = widget.currentUser;
  }

  void _togglePatrol() {
    setState(() {
      _isPatrolActive = !_isPatrolActive;
      if (_isPatrolActive) {
        _userProfile = _userProfile.copyWith(karma: _userProfile.karma + 10);
      }
    });
  }

  void _navigateToDetail(LostItem item) {
    setState(() {
      _selectedItem = item;
    });
  }

  void _openReportFlow() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ReportFlowSheet(),
    );
  }

  void _verifyUser() {
    setState(() {
      _userProfile = _userProfile.copyWith(
        isVerified: true,
        karma: _userProfile.karma + 500,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedItem != null) {
      return ItemDetailScreen(
        item: _selectedItem!,
        onBack: () => setState(() => _selectedItem = null),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      extendBody: true,
      appBar: _currentIndex == 3 ? null : _buildAppBar(),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            onItemTap: _navigateToDetail,
            userProfile: _userProfile,
            isPatrolActive: _isPatrolActive,
            onPatrolToggle: _togglePatrol,
          ),
          MapScreen(onItemTap: _navigateToDetail),
          InboxScreen(notifications: AppData.notifications),
          ProfileScreen(
            userProfile: _userProfile,
            onVerify: _verifyUser,
            onLogout: widget.onLogout,
            onProfileUpdate: (updatedProfile) {
              setState(() {
                _userProfile = updatedProfile;
              });
            },
          ),
        ],
      ),
      bottomNavigationBar: _buildCustomNavBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: _openReportFlow,
        backgroundColor: const Color(0xFF4F46E5),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF4F46E5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.shield_outlined, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("REUNITE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: -1)),
              Text("SAFE COMMUNITY", style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.indigo, letterSpacing: 1.2)),
            ],
          ),
        ],
      ),
      actions: [
        Stack(
          children: [
            IconButton(
              onPressed: () => setState(() => _currentIndex = 2),
              icon: const Icon(Icons.notifications_none_outlined),
            ),
            if (AppData.notifications.isNotEmpty)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: Text(
                    AppData.notifications.length.toString(),
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildCustomNavBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _navItem(0, Icons.home_filled, "Feed"),
              _navItem(1, Icons.map_outlined, "Map"),
              const SizedBox(width: 56), // Space for FAB
              _navItem(2, Icons.chat_bubble_outline, "Inbox"),
              _navItem(3, Icons.person_outline, "Profile"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    bool isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Icon(icon, color: isActive ? const Color(0xFF4F46E5) : Colors.grey[400], size: 22),
              if (index == 2 && AppData.notifications.isNotEmpty)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: isActive ? const Color(0xFF4F46E5) : Colors.grey[400], fontSize: 8, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}