import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../models/user_model.dart';
import '../data/app_data.dart';

class HomeScreen extends StatelessWidget {
  final Function(LostItem) onItemTap;
  final UserProfile userProfile;
  final bool isPatrolActive;
  final VoidCallback onPatrolToggle;
  
  const HomeScreen({
    super.key, 
    required this.onItemTap, 
    required this.userProfile,
    required this.isPatrolActive,
    required this.onPatrolToggle,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        // Simulate refresh
        await Future.delayed(const Duration(seconds: 1));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Feed refreshed!")),
        );
      },
      child: CustomScrollView(
        slivers: [
        SliverAppBar(
          floating: true,
          title: const Text("REUNITE", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -1)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              onPressed: () => _showSearchDialog(context),
              icon: const Icon(Icons.search),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none_outlined),
            ),
            const SizedBox(width: 8),
          ],
        ),
        
        // Community Patrol Widget
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isPatrolActive 
                  ? [const Color(0xFF4F46E5), const Color(0xFF7C3AED)]
                  : [Colors.grey.shade700, Colors.grey.shade500],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Community Patrol",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Switch(
                      value: isPatrolActive,
                      onChanged: (_) => onPatrolToggle(),
                      activeColor: Colors.white,
                    ),
                  ],
                ),
                Text(
                  isPatrolActive 
                    ? "Active: Earning 5 Karma/km for scan awareness."
                    : "Inactive: Enable to help neighbors as you walk.",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                if (isPatrolActive) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(
                    value: 0.6,
                    backgroundColor: Colors.white24,
                    valueColor: AlwaysStoppedAnimation(Colors.amber),
                  ),
                ],
              ],
            ),
          ),
        ),
        
        // AI Smart Matches
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "AI SMART MATCHES",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF4F46E5),
                  ),
                ),
              ),
              SizedBox(
                height: 160,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _getAIMatches().length,
                  itemBuilder: (context, index) => _buildMatchCard(_getAIMatches()[index]),
                ),
              ),
            ],
          ),
        ),
        
        // Recent Reports Section
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Text(
              "Recent Reports",
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
          ),
        ),
        
        // Items List
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => GestureDetector(
                onTap: () => onItemTap(AppData.mockItems[index]),
                child: _buildItemCard(AppData.mockItems[index]),
              ),
              childCount: AppData.mockItems.length,
            ),
          ),
        ),
        
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    ),
    );
  }

  List<Map<String, dynamic>> _getAIMatches() {
    return AppData.mockItems
        .where((item) => item.type == 'found' && item.category == 'Electronics')
        .map((item) => {
          'item': item,
          'confidence': 0.94,
        })
        .toList();
  }

  Widget _buildMatchCard(Map<String, dynamic> match) {
    final item = match['item'] as LostItem;
    final confidence = match['confidence'] as double;
    
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF4F46E5).withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
              child: Image.network(
                item.image,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text(
                  "${(confidence * 100).toInt()}% Match",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4F46E5),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.title,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Your Impact Score", style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      Text(userProfile.karma.toString(), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
                      const SizedBox(width: 8),
                      const Icon(Icons.emoji_events, color: Colors.amber, size: 28),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.star, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _miniStat("Items Returned", userProfile.itemsReturned.toString()),
              const SizedBox(width: 12),
              _miniStat("Trust Level", userProfile.trustLevel),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String val) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9)),
            Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        _actionBtn(Icons.search, "Lost", Colors.red[50]!, Colors.red),
        const SizedBox(width: 16),
        _actionBtn(Icons.camera_alt_outlined, "Found", Colors.green[50]!, Colors.green),
      ],
    );
  }

  Widget _actionBtn(IconData icon, String label, Color bg, Color? tint) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: tint, size: 20),
            ),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(LostItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(item.image, width: 80, height: 80, fit: BoxFit.cover),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(item.location, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("+${item.karma} Karma", style: const TextStyle(color: Color(0xFF4F46E5), fontSize: 10, fontWeight: FontWeight.bold)),
                    const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
  v
oid _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Search Items"),
        content: const TextField(
          decoration: InputDecoration(
            hintText: "Search for lost or found items...",
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Search feature coming soon!")),
              );
            },
            child: const Text("Search"),
          ),
        ],
      ),
    );
  }