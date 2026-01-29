class LostItem {
  final String id;
  final String type; // 'lost' or 'found'
  final String title;
  final String location;
  final String time;
  final String image;
  final int karma;
  final String description;
  final double top;
  final double left;
  final bool isVerified;
  final String category;
  final double confidence; // For AI matching
  final String reporterId;
  final DateTime timestamp;

  LostItem({
    required this.id,
    required this.type,
    required this.title,
    required this.location,
    required this.time,
    required this.image,
    required this.karma,
    required this.description,
    this.top = 0.0,
    this.left = 0.0,
    this.isVerified = false,
    this.category = 'Other',
    this.confidence = 0.0,
    this.reporterId = '',
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  LostItem copyWith({
    String? id,
    String? type,
    String? title,
    String? location,
    String? time,
    String? image,
    int? karma,
    String? description,
    double? top,
    double? left,
    bool? isVerified,
    String? category,
    double? confidence,
    String? reporterId,
    DateTime? timestamp,
  }) {
    return LostItem(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      location: location ?? this.location,
      time: time ?? this.time,
      image: image ?? this.image,
      karma: karma ?? this.karma,
      description: description ?? this.description,
      top: top ?? this.top,
      left: left ?? this.left,
      isVerified: isVerified ?? this.isVerified,
      category: category ?? this.category,
      confidence: confidence ?? this.confidence,
      reporterId: reporterId ?? this.reporterId,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

class AIMatch {
  final LostItem item;
  final double confidence;
  final String reason;

  AIMatch({
    required this.item,
    required this.confidence,
    this.reason = '',
  });
}

class ProximityAlert {
  final String id;
  final String title;
  final String body;
  final String time;
  final LostItem item;
  final double distance; // in meters
  final bool isRead;

  ProximityAlert({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.item,
    this.distance = 0.0,
    this.isRead = false,
  });

  ProximityAlert copyWith({
    String? id,
    String? title,
    String? body,
    String? time,
    LostItem? item,
    double? distance,
    bool? isRead,
  }) {
    return ProximityAlert(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      time: time ?? this.time,
      item: item ?? this.item,
      distance: distance ?? this.distance,
      isRead: isRead ?? this.isRead,
    );
  }
}

class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final String itemId;
  final String? imageUrl;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.timestamp,
    this.isRead = false,
    required this.itemId,
    this.imageUrl,
  });

  ChatMessage copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? message,
    DateTime? timestamp,
    bool? isRead,
    String? itemId,
    String? imageUrl,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      itemId: itemId ?? this.itemId,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}