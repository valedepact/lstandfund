import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/item_model.dart';
import '../data/app_data.dart';

class AdminScreen extends StatefulWidget {
  final UserProfile currentUser;
  
  const AdminScreen({super.key, required this.currentUser});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  int _selectedIndex = 0;

  // Mock admin data
  final List<UserProfile> _allUsers = [
    UserProfile(id: '1', name: 'Alex Rivera', karma: 1250, tier: 'Gold', isVerified: true, itemsReturned: 14, trustLevel: 'Gold'),
    UserProfile(id: '2', name: 'Sarah Johnson', karma: 890, tier: 'Silver', isVerified: false, itemsReturned: 8, trustLevel: 'Silver'),
    UserProfile(id: '3', name: 'Mike Chen', karma: 2100, tier: 'Platinum', isVerified: true, itemsReturned: 23, trustLevel: 'Platinum'),
    UserProfile(id: '4', name: 'Emma Davis', karma: 450, tier: 'Bronze', isVerified: false, itemsReturned: 3, trustLevel: 'Bronze'),
  ];

  final List<Map<String, dynamic>> _pendingReports = [
    {
      'id': 'r1',
      'title': 'iPhone 14 Pro',
      'type': 'lost',
      'user': 'John Doe',
      'location': 'Central Park',
      'status': 'pending',
      'flagged': false,
      'date': '2024-01-28',
    },
    {
      'id': 'r2',
      'title': 'Golden Retriever',
      'type': 'found',
      'user': 'Jane Smith',
      'location': 'Oak Street',
      'status': 'pending',
      'flagged': true,
      'date': '2024-01-27',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF4F46E5),
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard), text: "Overview"),
            Tab(icon: Icon(Icons.people), text: "Users"),
            Tab(icon: Icon(Icons.inventory), text: "Reports"),
            Tab(icon: Icon(Icons.settings), text: "Settings"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildUsersTab(),
          _buildReportsTab(),
          _buildSettingsTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats Cards
          Row(
            children: [
              Expanded(child: _buildStatCard("Total Users", "1,247", Icons.people, Colors.blue)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard("Active Reports", "89", Icons.inventory, Colors.green)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildStatCard("Successful Matches", "156", Icons.check_circle, Colors.orange)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard("Pending Reviews", "12", Icons.pending, Colors.red)),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Recent Activity
          const Text("Recent Activity", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              children: [
                _buildActivityItem("New user registered", "Sarah Johnson joined", "2 min ago", Icons.person_add, Colors.green),
                _buildActivityItem("Item reported", "iPhone found at Mall", "15 min ago", Icons.add_circle, Colors.blue),
                _buildActivityItem("Match confirmed", "Laptop reunited with owner", "1 hour ago", Icons.check_circle, Colors.orange),
                _buildActivityItem("Report flagged", "Suspicious activity detected", "2 hours ago", Icons.flag, Colors.red),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Quick Actions
          const Text("Quick Actions", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _buildQuickAction("Verify Users", Icons.verified_user, Colors.blue, () {
                  _showVerificationDialog();
                }),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildQuickAction("Review Reports", Icons.rate_review, Colors.orange, () {
                  _tabController.animateTo(2);
                }),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuickAction("Send Broadcast", Icons.campaign, Colors.green, () {
                  _showBroadcastDialog();
                }),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildQuickAction("System Settings", Icons.settings, Colors.grey, () {
                  _tabController.animateTo(3);
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab() {
    return Column(
      children: [
        // Search and Filter Bar
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[50],
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Search users...",
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () => _showFilterDialog(),
                icon: const Icon(Icons.filter_list),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ],
          ),
        ),
        
        // Users List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _allUsers.length,
            itemBuilder: (context, index) {
              final user = _allUsers[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundImage: NetworkImage("https://i.pravatar.cc/150?u=${user.id}"),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              if (user.isVerified) ...[
                                const SizedBox(width: 4),
                                const Icon(Icons.verified, color: Colors.blue, size: 16),
                              ],
                            ],
                          ),
                          Text("${user.karma} karma • ${user.tier}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'view', child: Text('View Profile')),
                        const PopupMenuItem(value: 'verify', child: Text('Verify User')),
                        const PopupMenuItem(value: 'suspend', child: Text('Suspend')),
                        const PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                      onSelected: (value) => _handleUserAction(value, user),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildReportsTab() {
    return Column(
      children: [
        // Filter Tabs
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _buildFilterChip("All", true),
              const SizedBox(width: 8),
              _buildFilterChip("Pending", false),
              const SizedBox(width: 8),
              _buildFilterChip("Flagged", false),
              const SizedBox(width: 8),
              _buildFilterChip("Approved", false),
            ],
          ),
        ),
        
        // Reports List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _pendingReports.length,
            itemBuilder: (context, index) {
              final report = _pendingReports[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: report['flagged'] ? Border.all(color: Colors.red, width: 2) : null,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: report['type'] == 'lost' ? Colors.red[100] : Colors.green[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            report['type'].toString().toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: report['type'] == 'lost' ? Colors.red : Colors.green,
                            ),
                          ),
                        ),
                        if (report['flagged']) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text("FLAGGED", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.red)),
                          ),
                        ],
                        const Spacer(),
                        Text(report['date'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(report['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text("by ${report['user']} • ${report['location']}", style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _approveReport(report['id']),
                            child: const Text("Approve"),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _rejectReport(report['id']),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                            child: const Text("Reject"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsTab() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text("System Settings", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        
        _buildSettingsTile("User Verification", "Manage verification requirements", Icons.verified_user, () {}),
        _buildSettingsTile("Content Moderation", "Configure auto-moderation rules", Icons.security, () {}),
        _buildSettingsTile("Notification Settings", "Manage system notifications", Icons.notifications, () {}),
        _buildSettingsTile("Karma System", "Adjust karma rules and rewards", Icons.star, () {}),
        
        const SizedBox(height: 32),
        const Text("Platform Analytics", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        
        _buildSettingsTile("User Analytics", "View detailed user statistics", Icons.analytics, () {}),
        _buildSettingsTile("Report Analytics", "Track report success rates", Icons.bar_chart, () {}),
        _buildSettingsTile("Export Data", "Download platform data", Icons.download, () {}),
        
        const SizedBox(height: 32),
        const Text("Danger Zone", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
        const SizedBox(height: 16),
        
        _buildSettingsTile("Backup Database", "Create system backup", Icons.backup, () {}, isDestructive: true),
        _buildSettingsTile("Reset Statistics", "Clear all analytics data", Icons.refresh, () {}, isDestructive: true),
        _buildSettingsTile("Maintenance Mode", "Enable maintenance mode", Icons.build, () {}, isDestructive: true),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const Spacer(),
              Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String title, String subtitle, String time, IconData icon, Color color) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
    );
  }

  Widget _buildQuickAction(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {},
      selectedColor: const Color(0xFF4F46E5).withOpacity(0.2),
      checkmarkColor: const Color(0xFF4F46E5),
    );
  }

  Widget _buildSettingsTile(String title, String subtitle, IconData icon, VoidCallback onTap, {bool isDestructive = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: isDestructive ? Colors.red : Colors.grey[600]),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isDestructive ? Colors.red : null)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
        tileColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _handleUserAction(String action, UserProfile user) {
    switch (action) {
      case 'view':
        _showUserDetails(user);
        break;
      case 'verify':
        _verifyUser(user);
        break;
      case 'suspend':
        _suspendUser(user);
        break;
      case 'delete':
        _deleteUser(user);
        break;
    }
  }

  void _showUserDetails(UserProfile user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(user.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Karma: ${user.karma}"),
            Text("Tier: ${user.tier}"),
            Text("Items Returned: ${user.itemsReturned}"),
            Text("Verified: ${user.isVerified ? 'Yes' : 'No'}"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  void _verifyUser(UserProfile user) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${user.name} has been verified")),
    );
  }

  void _suspendUser(UserProfile user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Suspend User"),
        content: Text("Are you sure you want to suspend ${user.name}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("${user.name} has been suspended")),
              );
            },
            child: const Text("Suspend", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _deleteUser(UserProfile user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete User"),
        content: Text("Are you sure you want to permanently delete ${user.name}? This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("${user.name} has been deleted")),
              );
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _approveReport(String reportId) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Report approved")),
    );
  }

  void _rejectReport(String reportId) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Report rejected")),
    );
  }

  void _showVerificationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Bulk User Verification"),
        content: const Text("Select verification criteria for bulk processing."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Process")),
        ],
      ),
    );
  }

  void _showBroadcastDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Send Broadcast"),
        content: const TextField(
          maxLines: 3,
          decoration: InputDecoration(
            hintText: "Enter broadcast message...",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Send")),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Filter Users"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CheckboxListTile(value: true, onChanged: (v) {}, title: const Text("Verified Users")),
            CheckboxListTile(value: false, onChanged: (v) {}, title: const Text("Unverified Users")),
            CheckboxListTile(value: false, onChanged: (v) {}, title: const Text("High Karma (1000+)")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Apply")),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}