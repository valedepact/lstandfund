import 'package:flutter/material.dart';
import '../models/item_model.dart';

class InboxScreen extends StatefulWidget {
  final List<ProximityAlert> notifications;
  
  const InboxScreen({super.key, required this.notifications});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final List<Map<String, dynamic>> _conversations = [
    {
      'id': '1',
      'name': 'Sarah Jenkins',
      'message': 'I found your MacBook!',
      'time': '12:45 PM',
      'unread': true,
      'avatar': 'https://i.pravatar.cc/150?u=sarah',
      'type': 'match',
    },
    {
      'id': '2',
      'name': 'Mark Wilson',
      'message': 'Is the dog still there?',
      'time': 'Yesterday',
      'unread': false,
      'avatar': 'https://i.pravatar.cc/150?u=mark',
      'type': 'inquiry',
    },
    {
      'id': '3',
      'name': 'Emma Davis',
      'message': 'Thank you so much for finding my keys!',
      'time': '2 days ago',
      'unread': false,
      'avatar': 'https://i.pravatar.cc/150?u=emma',
      'type': 'thanks',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Messages", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              Text(
                "You have ${_getUnreadCount()} unread message${_getUnreadCount() != 1 ? 's' : ''}", 
                style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)
              ),
            ],
          ),
        ),
        
        // Filter Tabs
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              _buildFilterTab("All", true),
              const SizedBox(width: 16),
              _buildFilterTab("Matches", false),
              const SizedBox(width: 16),
              _buildFilterTab("Alerts", false),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Messages List
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              // Proximity Alerts
              ...widget.notifications.map((alert) => _buildAlertTile(alert)),
              
              // Chat Conversations
              ..._conversations.map((conversation) => _buildChatTile(conversation)),
              
              const SizedBox(height: 100), // Bottom padding for nav bar
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterTab(String label, bool isActive) {
    return GestureDetector(
      onTap: () {
        // Handle filter selection
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("$label filter selected")),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF4F46E5) : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey[600],
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildAlertTile(ProximityAlert alert) {
    return GestureDetector(
      onTap: () => _handleAlertTap(alert),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.amber[50],
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.amber[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    "PROXIMITY ALERT",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(alert.time, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 12),
            Text(alert.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text(alert.body, style: const TextStyle(fontSize: 12, color: Colors.black87)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleSecureItem(alert),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Secure Item", style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => _dismissAlert(alert),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.orange),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Dismiss", style: TextStyle(fontSize: 12, color: Colors.orange)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatTile(Map<String, dynamic> conversation) {
    return GestureDetector(
      onTap: () => _openChat(conversation),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundImage: NetworkImage(conversation['avatar']),
                ),
                if (conversation['type'] == 'match')
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, color: Colors.white, size: 10),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        conversation['name'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (conversation['type'] == 'match') ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.star, color: Colors.amber, size: 14),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    conversation['message'],
                    style: TextStyle(
                      color: conversation['unread'] ? Colors.black : Colors.grey,
                      fontSize: 12,
                      fontWeight: conversation['unread'] ? FontWeight.bold : FontWeight.normal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  conversation['time'],
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                if (conversation['unread'])
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF4F46E5),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int _getUnreadCount() {
    return _conversations.where((conv) => conv['unread'] == true).length + widget.notifications.length;
  }

  void _handleAlertTap(ProximityAlert alert) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(alert.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(alert.body),
            const SizedBox(height: 16),
            const Text("Would you like to secure this item or get more details?"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Later"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _handleSecureItem(alert);
            },
            child: const Text("Secure Now"),
          ),
        ],
      ),
    );
  }

  void _handleSecureItem(ProximityAlert alert) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Securing ${alert.title}..."),
        backgroundColor: Colors.green,
        action: SnackBarAction(
          label: "View",
          onPressed: () {
            // Navigate to item details
          },
        ),
      ),
    );
  }

  void _dismissAlert(ProximityAlert alert) {
    setState(() {
      widget.notifications.remove(alert);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Alert dismissed")),
    );
  }

  void _openChat(Map<String, dynamic> conversation) {
    // Mark as read
    setState(() {
      conversation['unread'] = false;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(conversation: conversation),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final Map<String, dynamic> conversation;
  
  const ChatScreen({super.key, required this.conversation});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];

  @override
  void initState() {
    super.initState();
    // Load initial messages
    _messages.addAll([
      {
        'text': widget.conversation['message'],
        'isMe': false,
        'time': widget.conversation['time'],
      },
      {
        'text': 'Hi! Is this still available?',
        'isMe': true,
        'time': '12:30 PM',
      },
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: NetworkImage(widget.conversation['avatar']),
            ),
            const SizedBox(width: 12),
            Text(widget.conversation['name']),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isMe = message['isMe'];
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF4F46E5) : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          message['text'],
          style: TextStyle(
            color: isMe ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: "Type a message...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: const Color(0xFF4F46E5),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    setState(() {
      _messages.add({
        'text': _messageController.text,
        'isMe': true,
        'time': 'Now',
      });
    });

    _messageController.clear();

    // Simulate response
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _messages.add({
            'text': 'Thanks for your message! I\'ll get back to you soon.',
            'isMe': false,
            'time': 'Now',
          });
        });
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }
}