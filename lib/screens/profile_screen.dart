import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'admin_screen.dart';

class ProfileScreen extends StatelessWidget {
  final UserProfile userProfile;
  final VoidCallback onVerify;
  final Function(UserProfile) onProfileUpdate;
  final VoidCallback? onLogout;
  
  const ProfileScreen({
    super.key, 
    required this.userProfile, 
    required this.onVerify,
    required this.onProfileUpdate,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 100),
      children: [
        Row(
          children: [
            Stack(
              children: [
                GestureDetector(
                  onTap: () => _showProfilePictureOptions(context),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      image: const DecorationImage(
                        image: NetworkImage("https://i.pravatar.cc/150?u=me"), 
                        fit: BoxFit.cover,
                      ),
                      border: Border.all(color: Colors.grey[300]!, width: 2),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        color: Colors.black.withOpacity(0.3),
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 24),
                    ),
                  ),
                ),
                if (userProfile.isVerified)
                  const Positioned(
                    right: 0,
                    bottom: 0,
                    child: Icon(Icons.verified, color: Colors.blue, size: 24),
                  ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          userProfile.name, 
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _editProfile(context),
                        icon: const Icon(Icons.edit, size: 20),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.grey[100],
                          padding: const EdgeInsets.all(8),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "${userProfile.tier.toUpperCase()} MEMBER", 
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        
        // Enhanced Karma Dashboard
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Karma Economy", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(userProfile.karma.toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.indigo)),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: userProfile.karma / 5000,
                backgroundColor: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
                minHeight: 10,
                valueColor: const AlwaysStoppedAnimation(Color(0xFF4F46E5)),
              ),
              const SizedBox(height: 10),
              const Text(
                "Level up to unlock local merchant discounts",
                style: TextStyle(fontSize: 10, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _miniStat("Items Returned", userProfile.itemsReturned.toString()),
                  _miniStat("Trust Level", userProfile.trustLevel),
                ],
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 32),
        const Text("Account Settings", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        
        if (!userProfile.isVerified)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: ElevatedButton.icon(
              onPressed: onVerify,
              icon: const Icon(Icons.shield_outlined),
              label: const Text("Verify Identity for +500 Karma"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
          ),
        
        GestureDetector(
          onTap: () => _editProfile(context),
          child: _settingsTile(Icons.person_outline, "Edit Profile", Colors.blue),
        ),
        
        // Admin Access (only show for admin users)
        if (_isAdminUser())
          GestureDetector(
            onTap: () => _openAdminPanel(context),
            child: _settingsTile(Icons.admin_panel_settings, "Admin Panel", Colors.purple),
          ),
        _settingsTile(Icons.verified_user_outlined, "Identity ${userProfile.isVerified ? 'Verified' : 'Unverified'}", userProfile.isVerified ? Colors.green : Colors.orange),
        _settingsTile(Icons.notifications_outlined, "Notification Settings", Colors.blue),
        _settingsTile(Icons.help_outline, "Help & Support", Colors.grey),
        GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text("Logout"),
                content: const Text("Are you sure you want to logout?"),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel"),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onLogout?.call();
                    },
                    child: const Text("Logout", style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
          },
          child: _settingsTile(Icons.logout, "Logout", Colors.red),
        ),
      ],
    );
  }

  void _showProfilePictureOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Change Profile Picture", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Take Photo"),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Camera feature coming soon!")),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Choose from Gallery"),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Gallery feature coming soon!")),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text("Remove Photo"),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Photo removed")),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _editProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          userProfile: userProfile,
          onSave: onProfileUpdate,
        ),
      ),
    );
  }

  void _openAdminPanel(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminScreen(currentUser: userProfile),
      ),
    );
  }

  bool _isAdminUser() {
    // Check if user is admin based on specific criteria
    return userProfile.name == "Admin User" || 
           userProfile.id == "admin1" ||
           userProfile.karma >= 5000 ||
           userProfile.tier == "Platinum";
  }

  Widget _miniStat(String label, String val) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 9)),
            Text(val, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _settingsTile(IconData icon, String title, Color tint) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Icon(icon, color: tint, size: 20),
          const SizedBox(width: 16),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const Spacer(),
          const Icon(Icons.chevron_right, color: Colors.grey, size: 16),
        ],
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  final UserProfile userProfile;
  final Function(UserProfile) onSave;

  const EditProfileScreen({
    super.key,
    required this.userProfile,
    required this.onSave,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;
  late TextEditingController _bioController;
  
  bool _notificationsEnabled = true;
  bool _locationSharingEnabled = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userProfile.name);
    _emailController = TextEditingController(text: "alex.rivera@email.com");
    _phoneController = TextEditingController(text: "+1 (555) 123-4567");
    _locationController = TextEditingController(text: "San Francisco, CA");
    _bioController = TextEditingController(text: "Helping reunite people with their lost items!");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: const Text("Save", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Picture Section
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: const DecorationImage(
                        image: NetworkImage("https://i.pravatar.cc/150?u=me"),
                        fit: BoxFit.cover,
                      ),
                      border: Border.all(color: Colors.grey[300]!, width: 3),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFF4F46E5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Basic Information
            const Text("Basic Information", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            _buildTextField("Full Name", _nameController, Icons.person),
            const SizedBox(height: 16),
            
            _buildTextField("Email", _emailController, Icons.email),
            const SizedBox(height: 16),
            
            _buildTextField("Phone", _phoneController, Icons.phone),
            const SizedBox(height: 16),
            
            _buildTextField("Location", _locationController, Icons.location_on),
            const SizedBox(height: 16),
            
            _buildTextField("Bio", _bioController, Icons.info, maxLines: 3),
            
            const SizedBox(height: 32),
            
            // Privacy Settings
            const Text("Privacy Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            _buildSwitchTile(
              "Push Notifications",
              "Receive alerts for nearby items",
              _notificationsEnabled,
              (value) => setState(() => _notificationsEnabled = value),
            ),
            
            _buildSwitchTile(
              "Location Sharing",
              "Share your location for better matches",
              _locationSharingEnabled,
              (value) => setState(() => _locationSharingEnabled = value),
            ),
            
            const SizedBox(height: 32),
            
            // Trust & Safety
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.security, color: Colors.blue[700]),
                      const SizedBox(width: 12),
                      const Text("Trust & Safety", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text("Your profile helps build trust in the community. Complete profiles get better response rates."),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: 0.8,
                    backgroundColor: Colors.blue[100],
                    valueColor: AlwaysStoppedAnimation(Colors.blue[600]),
                  ),
                  const SizedBox(height: 8),
                  const Text("Profile 80% complete", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.grey[600]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF4F46E5)),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF4F46E5),
          ),
        ],
      ),
    );
  }

  void _saveProfile() {
    final updatedProfile = widget.userProfile.copyWith(
      name: _nameController.text,
    );
    
    widget.onSave(updatedProfile);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Profile updated successfully!"),
        backgroundColor: Colors.green,
      ),
    );
    
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    super.dispose();
  }
}