import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_models.dart';
import '../seed_data.dart';

class FirestoreService {
  FirestoreService._();

  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get places =>
      _db.collection('places');
  CollectionReference<Map<String, dynamic>> get events =>
      _db.collection('events');
  CollectionReference<Map<String, dynamic>> get reviews =>
      _db.collection('reviews');

  Stream<AppUserProfile?> streamUserProfile(String uid) {
    return users.doc(uid).snapshots().map((doc) {
      if (!doc.exists) {
        return null;
      }
      return AppUserProfile.fromDoc(doc);
    });
  }

  Future<void> upsertUserProfile({
    required String uid,
    required String email,
    required String name,
    required String avatarUrl,
    bool isAdmin = false,
  }) async {
    await users.doc(uid).set({
      'uid': uid,
      'email': email,
      'name': name,
      'avatarUrl': avatarUrl,
      'isAdmin': isAdmin,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> queueWelcomeEmail({
    required String email,
    required String name,
  }) async {
    await _db.collection('mail').add({
      'to': <String>[email],
      'message': {
        'subject': 'Welcome to Taraz Discover!',
        'html':
            '<h2>Welcome to Taraz Discover!</h2><p>Hello $name, discover the best places in Taraz, Kazakhstan.</p>',
      },
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Place>> streamPlaces({
    String category = 'all',
    String search = '',
  }) {
    Query<Map<String, dynamic>> query = places;
    if (category != 'all') {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map((snapshot) {
      final lower = search.trim().toLowerCase();
      final allPlaces = snapshot.docs.map(Place.fromDoc).toList()
        ..sort(
          (a, b) => (b.createdAt ?? DateTime(1900)).compareTo(
            a.createdAt ?? DateTime(1900),
          ),
        );
      if (lower.isEmpty) {
        return allPlaces;
      }
      return allPlaces
          .where((place) => place.name.toLowerCase().contains(lower))
          .toList();
    });
  }

  Stream<Place?> streamPlace(String placeId) {
    return places.doc(placeId).snapshots().map((doc) {
      if (!doc.exists) {
        return null;
      }
      return Place.fromDoc(doc);
    });
  }

  Future<String> savePlace({
    required String name,
    required String description,
    required String category,
    required String address,
    required double latitude,
    required double longitude,
    required String imageUrl,
    String openingHours = 'Open daily',
    String era = 'Taraz Landmark',
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await places.add({
      'name': name,
      'description': description,
      'category': category,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'imageUrl': imageUrl,
      'rating': 0.0,
      'openingHours': openingHours,
      'era': era,
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> updatePlace({
    required String placeId,
    required String name,
    required String description,
    required String category,
    required String address,
    String? imageUrl,
    String? openingHours,
    String? era,
  }) async {
    await places.doc(placeId).update({
      'name': name,
      'description': description,
      'category': category,
      'address': address,
      if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
      if (openingHours != null && openingHours.isNotEmpty)
        'openingHours': openingHours,
      if (era != null && era.isNotEmpty) 'era': era,
    });
  }

  Future<void> deletePlace(String placeId) async {
    final reviewSnapshot = await reviews
        .where('placeId', isEqualTo: placeId)
        .get();
    for (final doc in reviewSnapshot.docs) {
      await doc.reference.delete();
    }
    await places.doc(placeId).delete();
  }

  Stream<List<Review>> streamReviews(String placeId) {
    return reviews.where('placeId', isEqualTo: placeId).snapshots().map((
      snapshot,
    ) {
      final list = snapshot.docs.map(Review.fromDoc).toList();
      list.sort(
        (a, b) => (b.createdAt ?? DateTime(1900)).compareTo(
          a.createdAt ?? DateTime(1900),
        ),
      );
      return list;
    });
  }

  Future<void> addReview({
    required String placeId,
    required String userId,
    required String userName,
    required double rating,
    required String comment,
  }) async {
    await reviews.add({
      'placeId': placeId,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _refreshPlaceRating(placeId);
  }

  Future<void> updateReview({
    required String reviewId,
    required String placeId,
    required double rating,
    required String comment,
  }) async {
    await reviews.doc(reviewId).update({'rating': rating, 'comment': comment});
    await _refreshPlaceRating(placeId);
  }

  Future<void> deleteReview({
    required String reviewId,
    required String placeId,
  }) async {
    await reviews.doc(reviewId).delete();
    await _refreshPlaceRating(placeId);
  }

  Future<void> _refreshPlaceRating(String placeId) async {
    final reviewSnapshot = await reviews
        .where('placeId', isEqualTo: placeId)
        .get();
    if (reviewSnapshot.docs.isEmpty) {
      await places.doc(placeId).update({'rating': 0.0});
      return;
    }
    final total = reviewSnapshot.docs.fold<double>(
      0,
      (runningTotal, doc) =>
          runningTotal + ((doc.data()['rating'] as num?)?.toDouble() ?? 0),
    );
    final average = total / reviewSnapshot.docs.length;
    await places.doc(placeId).update({
      'rating': double.parse(average.toStringAsFixed(1)),
    });
  }

  Stream<List<EventItem>> streamEvents({String category = 'all'}) {
    Query<Map<String, dynamic>> query = events;
    if (category != 'all') {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map((snapshot) {
      final list = snapshot.docs.map(EventItem.fromDoc).toList();
      list.sort(
        (a, b) =>
            (a.date ?? DateTime(2100)).compareTo(b.date ?? DateTime(2100)),
      );
      return list;
    });
  }

  Future<void> addEvent({
    required String title,
    required String description,
    required String imageUrl,
    required DateTime date,
    required String location,
    required String category,
    required String entryLabel,
  }) async {
    await events.add({
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'date': Timestamp.fromDate(date),
      'location': location,
      'category': category,
      'entryLabel': entryLabel,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateProfile({
    required String uid,
    String? name,
    String? avatarUrl,
  }) async {
    await users.doc(uid).set({
      ...?(name?.isNotEmpty ?? false ? {'name': name} : null),
      ...?(avatarUrl != null ? {'avatarUrl': avatarUrl} : null),
    }, SetOptions(merge: true));
  }

  Future<void> toggleSavedPlace({
    required String uid,
    required Place place,
  }) async {
    final doc = users.doc(uid).collection('savedPlaces').doc(place.id);
    final snapshot = await doc.get();
    if (snapshot.exists) {
      await doc.delete();
      return;
    }
    await doc.set({
      'placeId': place.id,
      'name': place.name,
      'image': place.imageUrl,
      'category': place.category,
      'rating': place.rating,
      'location': 'Taraz, Kazakhstan',
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeSavedPlace({
    required String uid,
    required String placeId,
  }) {
    return users.doc(uid).collection('savedPlaces').doc(placeId).delete();
  }

  Stream<List<SavedPlace>> streamSavedPlaces(String uid) {
    return users
        .doc(uid)
        .collection('savedPlaces')
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(SavedPlace.fromDoc).toList());
  }

  Stream<bool> streamIsSaved({required String uid, required String placeId}) {
    return users
        .doc(uid)
        .collection('savedPlaces')
        .doc(placeId)
        .snapshots()
        .map((snapshot) => snapshot.exists);
  }

  Stream<List<Review>> streamUserReviews(String uid) {
    return reviews.where('userId', isEqualTo: uid).snapshots().map((snapshot) {
      final list = snapshot.docs.map(Review.fromDoc).toList();
      list.sort(
        (a, b) => (b.createdAt ?? DateTime(1900)).compareTo(
          a.createdAt ?? DateTime(1900),
        ),
      );
      return list;
    });
  }

  Future<ProfileStats> getProfileStats(String uid) async {
    final results = await Future.wait([
      places.where('createdBy', isEqualTo: uid).count().get(),
      users.doc(uid).collection('savedPlaces').count().get(),
      reviews.where('userId', isEqualTo: uid).count().get(),
    ]);
    return ProfileStats(
      placesAdded: results[0].count ?? 0,
      savedPlaces: results[1].count ?? 0,
      reviewsWritten: results[2].count ?? 0,
    );
  }

  Future<void> seedSampleData() async {
    await seedTarazDiscoverData();
  }
}
