import '../models/item_model.dart';
import '../models/user_model.dart';

class AppData {
  static final List<LostItem> mockItems = [
    LostItem(
      id: '1',
      type: 'lost',
      title: 'Blue MacBook Pro',
      location: 'Gate 4, Airport',
      time: '2h ago',
      image: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400',
      karma: 150,
      description: 'Silver 14-inch with a small scratch on the logo. Left near the charging station.',
      top: 0.3,
      left: 0.2,
      isVerified: true,
      category: 'Electronics',
      reporterId: 'user2',
    ),
    LostItem(
      id: '2',
      type: 'found',
      title: 'Golden Retriever',
      location: 'Oak Street Park',
      time: '45m ago',
      image: 'https://images.unsplash.com/photo-1552053831-71594a27632d?w=400',
      karma: 300,
      description: 'Found wandering near the fountain. Very friendly, wearing a blue collar.',
      top: 0.5,
      left: 0.6,
      isVerified: false,
      category: 'Pets',
      reporterId: 'user3',
    ),
    LostItem(
      id: '3',
      type: 'found',
      title: 'Apple Laptop',
      location: 'Starbucks Central',
      time: '1h ago',
      image: 'https://images.unsplash.com/photo-1611186871348-b1ce696e52c9?w=400',
      karma: 200,
      description: 'Found on table, appears to be forgotten. Has stickers on the back.',
      top: 0.35,
      left: 0.28,
      isVerified: true,
      category: 'Electronics',
      reporterId: 'user4',
    ),
    LostItem(
      id: '4',
      type: 'lost',
      title: 'Black Wallet',
      location: 'Downtown Metro',
      time: '3h ago',
      image: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400',
      karma: 100,
      description: 'Leather wallet with initials "JD". Contains important cards.',
      top: 0.7,
      left: 0.4,
      isVerified: false,
      category: 'Personal Items',
      reporterId: 'user5',
    ),
  ];

  static List<AIMatch> get aiMatches {
    return mockItems
        .where((item) => item.type == 'found' && item.category == 'Electronics')
        .map((item) => AIMatch(
              item: item,
              confidence: 0.94,
              reason: 'Similar device type and location proximity',
            ))
        .toList();
  }

  static final List<ProximityAlert> notifications = [
    ProximityAlert(
      id: 'alert1',
      title: "Nearby Item Found",
      body: "A device matching your 'Laptop' report was found 300m away.",
      time: "Just now",
      item: mockItems[2],
      distance: 300,
    ),
    ProximityAlert(
      id: 'alert2',
      title: "Potential Match",
      body: "Someone reported finding a wallet near your lost item location.",
      time: "5m ago",
      item: mockItems[3],
      distance: 150,
    ),
  ];

  static final List<ChatMessage> chatMessages = [
    ChatMessage(
      id: 'msg1',
      senderId: 'user2',
      senderName: 'Sarah Jenkins',
      message: 'I found your MacBook! Can we meet at the airport?',
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      itemId: '1',
    ),
    ChatMessage(
      id: 'msg2',
      senderId: 'user3',
      senderName: 'Mark Wilson',
      message: 'Is the dog still at the park? I can help look for the owner.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      isRead: true,
      itemId: '2',
    ),
    ChatMessage(
      id: 'msg3',
      senderId: 'user4',
      senderName: 'Emma Davis',
      message: 'I have the laptop from Starbucks. Please verify it\'s yours.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      itemId: '3',
    ),
  ];

  static List<LostItem> get nearbyItems {
    return mockItems.where((item) => 
      item.type == 'found' || 
      (item.type == 'lost' && item.reporterId != 'user1')
    ).toList();
  }

  static List<LostItem> get userItems {
    return mockItems.where((item) => item.reporterId == 'user1').toList();
  }
}