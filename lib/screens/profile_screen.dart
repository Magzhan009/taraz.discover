import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/app_models.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'edit_profile_screen.dart';
import 'place_detail_screen.dart';
import 'review_form_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _changeAvatar(BuildContext context, String uid) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) {
      return;
    }
    final avatarUrl = await StorageService.instance.uploadFile(
      file: File(picked.path),
      folder: 'avatars',
      fileName: '${uid}_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await FirestoreService.instance.updateProfile(
      uid: uid,
      avatarUrl: avatarUrl,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Avatar updated')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: AppEmptyState(
          icon: Icons.person_off,
          message: 'No user session found.',
        ),
      );
    }

    return StreamBuilder<AppUserProfile?>(
      stream: FirestoreService.instance.streamUserProfile(user.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: AppLoadingState(label: 'Loading profile...'),
          );
        }
        final profile = snapshot.data!;
        return Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: AppTheme.chip,
                      backgroundImage: profile.avatarUrl.isNotEmpty
                          ? NetworkImage(profile.avatarUrl)
                          : null,
                      child: profile.avatarUrl.isEmpty
                          ? Text(
                              profile.initials,
                              style: const TextStyle(
                                color: AppTheme.navy,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      profile.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      profile.email,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    EditProfileScreen(profile: profile),
                              ),
                            );
                          },
                          child: const Text('Edit Profile'),
                        ),
                        OutlinedButton(
                          onPressed: () => _changeAvatar(context, user.uid),
                          child: const Text('Change Avatar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              FutureBuilder<ProfileStats>(
                future: FirestoreService.instance.getProfileStats(user.uid),
                builder: (context, statsSnapshot) {
                  if (!statsSnapshot.hasData) {
                    return const SizedBox(
                      height: 108,
                      child: AppLoadingState(label: 'Loading your stats...'),
                    );
                  }
                  final stats = statsSnapshot.data!;
                  return Row(
                    children: [
                      _StatCard(
                        label: 'Places Added',
                        value: stats.placesAdded,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'Saved Places',
                        value: stats.savedPlaces,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'Reviews Written',
                        value: stats.reviewsWritten,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              const AppSectionHeader(title: 'My Saved Places'),
              const SizedBox(height: 14),
              StreamBuilder<List<SavedPlace>>(
                stream: FirestoreService.instance.streamSavedPlaces(user.uid),
                builder: (context, savedSnapshot) {
                  if (!savedSnapshot.hasData) {
                    return const SizedBox(
                      height: 200,
                      child: AppLoadingState(label: 'Loading saved places...'),
                    );
                  }
                  final places = savedSnapshot.data!;
                  if (places.isEmpty) {
                    return const AppEmptyState(
                      icon: Icons.bookmark_border_rounded,
                      message: 'You have not saved any places yet.',
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: places.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final place = places[index];
                      return Dismissible(
                        key: ValueKey(place.placeId),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          decoration: BoxDecoration(
                            color: AppTheme.terracotta,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: const Icon(
                            Icons.bookmark_remove_rounded,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (_) {
                          FirestoreService.instance.removeSavedPlace(
                            uid: user.uid,
                            placeId: place.placeId,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${place.name} removed from saved places',
                              ),
                            ),
                          );
                        },
                        child: Card(
                          margin: EdgeInsets.zero,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PlaceDetailScreen(placeId: place.placeId),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 120,
                                  child: AppNetworkImage(
                                    imageUrl: place.imageUrl,
                                    height: 120,
                                    borderRadius: BorderRadius.zero,
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          place.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          categoryLabel(place.category),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodyMedium,
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              size: 18,
                                              color: Color(0xFF7D5A00),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              place.rating.toStringAsFixed(1),
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodyMedium,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          place.location,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: IconButton(
                                    onPressed: () {
                                      FirestoreService.instance
                                          .removeSavedPlace(
                                            uid: user.uid,
                                            placeId: place.placeId,
                                          );
                                    },
                                    icon: const Icon(
                                      Icons.bookmark_rounded,
                                      color: AppTheme.terracotta,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 28),
              const AppSectionHeader(title: 'My Reviews'),
              const SizedBox(height: 14),
              StreamBuilder<List<Review>>(
                stream: FirestoreService.instance.streamUserReviews(user.uid),
                builder: (context, reviewSnapshot) {
                  if (!reviewSnapshot.hasData) {
                    return const AppLoadingState(
                      label: 'Loading your reviews...',
                    );
                  }
                  final reviews = reviewSnapshot.data!;
                  if (reviews.isEmpty) {
                    return const AppEmptyState(
                      icon: Icons.rate_review_outlined,
                      message: 'You have not written any reviews yet.',
                    );
                  }
                  return Column(
                    children: reviews.map((review) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      review.userName,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                  ),
                                  RatingPill(rating: review.rating),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                review.comment,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  OutlinedButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => ReviewFormScreen(
                                            placeId: review.placeId,
                                            existingReview: review,
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text('Edit'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () =>
                                        FirestoreService.instance.deleteReview(
                                          reviewId: review.id,
                                          placeId: review.placeId,
                                        ),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              if (profile.isAdmin) ...[
                const SizedBox(height: 18),
                OutlinedButton(
                  onPressed: () async {
                    await FirestoreService.instance.seedSampleData();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Sample data checked and seeded if needed.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Seed Sample Data'),
                ),
              ],
              const SizedBox(height: 28),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                ),
                onPressed: () => AuthService.instance.signOut(),
                child: const Text('Sign Out'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            Text('$value', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
