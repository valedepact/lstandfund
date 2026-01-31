class UserProfile {
  final String id;
  final String name;
  final int karma;
  final String tier;
  final bool isVerified;
  final int itemsReturned;
  final String trustLevel;
  final String avatarUrl;
  final String location;

  UserProfile({
    required this.id,
    required this.name,
    required this.karma,
    required this.tier,
    required this.isVerified,
    required this.itemsReturned,
    required this.trustLevel,
    this.avatarUrl = 'https://i.pravatar.cc/150?u=me',
    this.location = 'San Francisco, CA',
  });

  String get karmaTier {
    if (karma >= 5000) return 'Platinum';
    if (karma >= 2000) return 'Gold';
    if (karma >= 1000) return 'Silver';
    return 'Bronze';
  }

  double get karmaProgress {
    if (karma >= 5000) return 1.0;
    if (karma >= 2000) return karma / 5000;
    if (karma >= 1000) return karma / 2000;
    return karma / 1000;
  }

  UserProfile copyWith({
    String? id,
    String? name,
    int? karma,
    String? tier,
    bool? isVerified,
    int? itemsReturned,
    String? trustLevel,
    String? avatarUrl,
    String? location,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      karma: karma ?? this.karma,
      tier: tier ?? this.tier,
      isVerified: isVerified ?? this.isVerified,
      itemsReturned: itemsReturned ?? this.itemsReturned,
      trustLevel: trustLevel ?? this.trustLevel,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      location: location ?? this.location,
    );
  }
}