import 'package:cloud_firestore/cloud_firestore.dart';

class AppUserProfile {
  const AppUserProfile({
    required this.uid,
    required this.email,
    required this.name,
    required this.avatarUrl,
    required this.createdAt,
    required this.isAdmin,
  });

  final String uid;
  final String email;
  final String name;
  final String avatarUrl;
  final DateTime? createdAt;
  final bool isAdmin;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return 'TD';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory AppUserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return AppUserProfile(
      uid: data['uid'] as String? ?? doc.id,
      email: data['email'] as String? ?? '',
      name: data['name'] as String? ?? 'Explorer',
      avatarUrl: data['avatarUrl'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      isAdmin: data['isAdmin'] as bool? ?? false,
    );
  }
}

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.rating,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.openingHours,
    required this.era,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String imageUrl;
  final double rating;
  final double latitude;
  final double longitude;
  final String address;
  final String openingHours;
  final String era;
  final String createdBy;
  final DateTime? createdAt;

  factory Place.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Place(
      id: doc.id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? 'history',
      imageUrl: data['imageUrl'] as String? ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      latitude: (data['latitude'] as num?)?.toDouble() ?? 42.9,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 71.36,
      address: data['address'] as String? ?? '',
      openingHours: data['openingHours'] as String? ?? 'Open daily',
      era: data['era'] as String? ?? 'Taraz Landmark',
      createdBy: data['createdBy'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

class SavedPlace {
  const SavedPlace({
    required this.placeId,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.rating,
    required this.location,
    required this.savedAt,
  });

  final String placeId;
  final String name;
  final String imageUrl;
  final String category;
  final double rating;
  final String location;
  final DateTime? savedAt;

  factory SavedPlace.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return SavedPlace(
      placeId: data['placeId'] as String? ?? doc.id,
      name: data['name'] as String? ?? '',
      imageUrl: data['image'] as String? ?? '',
      category: data['category'] as String? ?? 'history',
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      location: data['location'] as String? ?? 'Taraz, Kazakhstan',
      savedAt: (data['savedAt'] as Timestamp?)?.toDate(),
    );
  }
}

class EventItem {
  const EventItem({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.date,
    required this.location,
    required this.category,
    required this.entryLabel,
  });

  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final DateTime? date;
  final String location;
  final String category;
  final String entryLabel;

  factory EventItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return EventItem(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      date: (data['date'] as Timestamp?)?.toDate(),
      location: data['location'] as String? ?? '',
      category: data['category'] as String? ?? 'festival',
      entryLabel: data['entryLabel'] as String? ?? 'Free Entry',
    );
  }
}

class Review {
  const Review({
    required this.id,
    required this.placeId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String placeId;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime? createdAt;

  factory Review.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Review(
      id: doc.id,
      placeId: data['placeId'] as String? ?? '',
      userId: data['userId'] as String? ?? '',
      userName: data['userName'] as String? ?? 'Traveler',
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      comment: data['comment'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

class ProfileStats {
  const ProfileStats({
    required this.placesAdded,
    required this.savedPlaces,
    required this.reviewsWritten,
  });

  final int placesAdded;
  final int savedPlaces;
  final int reviewsWritten;
}

const List<String> placeCategories = <String>[
  'all',
  'history',
  'food',
  'nature',
  'entertainment',
];

const List<String> eventCategories = <String>[
  'all',
  'concert',
  'festival',
  'exhibition',
];

String categoryLabel(String category) {
  switch (category) {
    case 'history':
      return 'History';
    case 'food':
      return 'Food';
    case 'nature':
      return 'Nature';
    case 'entertainment':
      return 'Entertainment';
    case 'concert':
      return 'Concerts';
    case 'festival':
      return 'Festivals';
    case 'exhibition':
      return 'Exhibitions';
    default:
      return 'All';
  }
}
