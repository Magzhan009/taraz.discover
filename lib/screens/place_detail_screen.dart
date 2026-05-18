import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/app_models.dart';
import '../services/firestore_service.dart';
import '../widgets/common_widgets.dart';
import 'place_form_screen.dart';
import 'review_form_screen.dart';

class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({super.key, required this.placeId});

  final String placeId;

  static const String _placeLocation = 'Taraz, Kazakhstan';

  Future<void> _openDirections(Place place) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${place.latitude},${place.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _sharePlace(Place place) {
    return SharePlus.instance.share(
      ShareParams(
        title: place.name,
        subject: 'Discover ${place.name}',
        text:
            '${place.name}\n$_placeLocation\n${place.address}\n\n${place.description}',
      ),
    );
  }

  void _showSignedOutMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sign in to save places to your profile.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      body: StreamBuilder<Place?>(
        stream: FirestoreService.instance.streamPlace(placeId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const AppLoadingState(label: 'Loading place details...');
          }
          final place = snapshot.data;
          if (place == null) {
            return const AppEmptyState(
              icon: Icons.location_off_outlined,
              message: 'This place is no longer available.',
            );
          }
          final canEdit = currentUserId == place.createdBy;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                actions: [
                  StreamBuilder<bool>(
                    stream: currentUserId == null
                        ? Stream.value(false)
                        : FirestoreService.instance.streamIsSaved(
                            uid: currentUserId,
                            placeId: place.id,
                          ),
                    builder: (context, savedSnapshot) {
                      final isSaved = savedSnapshot.data ?? false;
                      return IconButton(
                        tooltip: isSaved ? 'Remove bookmark' : 'Save place',
                        onPressed: () {
                          if (currentUserId == null) {
                            _showSignedOutMessage(context);
                            return;
                          }
                          FirestoreService.instance.toggleSavedPlace(
                            uid: currentUserId,
                            place: place,
                          );
                        },
                        icon: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isSaved ? Colors.amber.shade300 : Colors.white,
                        ),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: 'Share place',
                    onPressed: () => _sharePlace(place),
                    icon: const Icon(Icons.ios_share_rounded),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'place-hero-${place.id}',
                        child: AppNetworkImage(
                          imageUrl: place.imageUrl,
                          height: 320,
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.12),
                              Colors.black.withValues(alpha: 0.68),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 20,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    categoryLabel(place.category).toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    place.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(color: Colors.white),
                                  ),
                                ],
                              ),
                            ),
                            RatingPill(rating: place.rating),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _HeadlineCard(place: place),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          Chip(
                            avatar: const Icon(
                              Icons.category_outlined,
                              size: 18,
                            ),
                            label: Text(categoryLabel(place.category)),
                          ),
                          Chip(
                            avatar: const Icon(Icons.place_outlined, size: 18),
                            label: const Text(_placeLocation),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'About',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        place.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 18),
                      _InfoRow(
                        icon: Icons.location_on_outlined,
                        title: 'Address',
                        value: place.address,
                      ),
                      const SizedBox(height: 14),
                      _InfoRow(
                        icon: Icons.access_time_rounded,
                        title: 'Opening Hours',
                        value: place.openingHours,
                      ),
                      const SizedBox(height: 14),
                      _InfoRow(
                        icon: Icons.history_edu_outlined,
                        title: 'Era / Period',
                        value: place.era,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Map Preview',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      _PlaceMapPreview(place: place),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => _openDirections(place),
                        child: const Text('Get Directions'),
                      ),
                      if (canEdit) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        PlaceFormScreen(existingPlace: place),
                                  ),
                                );
                              },
                              child: const Text('Edit Place'),
                            ),
                            OutlinedButton(
                              onPressed: () async {
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Delete place?'),
                                    content: const Text(
                                      'Are you sure you want to delete this place?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(false),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(true),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirmed != true || !context.mounted) {
                                  return;
                                }
                                final navigator = Navigator.of(context);
                                await FirestoreService.instance.deletePlace(
                                  place.id,
                                );
                                navigator.pop();
                              },
                              child: const Text('Delete Place'),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Reviews',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ),
                          ElevatedButton(
                            onPressed: currentUserId == null
                                ? null
                                : () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ReviewFormScreen(placeId: place.id),
                                      ),
                                    );
                                  },
                            child: const Text('Add Review'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      StreamBuilder<List<Review>>(
                        stream: FirestoreService.instance.streamReviews(
                          place.id,
                        ),
                        builder: (context, reviewSnapshot) {
                          if (!reviewSnapshot.hasData) {
                            return const AppLoadingState(
                              label: 'Loading reviews...',
                            );
                          }
                          final reviews = reviewSnapshot.data!;
                          if (reviews.isEmpty) {
                            return const AppEmptyState(
                              icon: Icons.chat_bubble_outline,
                              message:
                                  'No reviews yet. Be the first to share your experience.',
                            );
                          }
                          return Column(
                            children: reviews.map((review) {
                              final isMine = review.userId == currentUserId;
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                          RatingBarIndicator(
                                            rating: review.rating,
                                            itemCount: 5,
                                            itemSize: 18,
                                            itemBuilder: (context, index) =>
                                                const Icon(
                                                  Icons.star_rounded,
                                                  color: Colors.amber,
                                                ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(review.comment),
                                      if (isMine) ...[
                                        const SizedBox(height: 12),
                                        Wrap(
                                          spacing: 10,
                                          children: [
                                            OutlinedButton(
                                              onPressed: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        ReviewFormScreen(
                                                          placeId: place.id,
                                                          existingReview:
                                                              review,
                                                        ),
                                                  ),
                                                );
                                              },
                                              child: const Text('Edit'),
                                            ),
                                            OutlinedButton(
                                              onPressed: () => FirestoreService
                                                  .instance
                                                  .deleteReview(
                                                    reviewId: review.id,
                                                    placeId: place.id,
                                                  ),
                                              child: const Text('Delete'),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeadlineCard extends StatelessWidget {
  const _HeadlineCard({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  place.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(width: 12),
              RatingPill(rating: place.rating),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.category_outlined, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  categoryLabel(place.category),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  PlaceDetailScreen._placeLocation,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceMapPreview extends StatelessWidget {
  const _PlaceMapPreview({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 220,
        child: GoogleMap(
          initialCameraPosition: CameraPosition(
            target: LatLng(place.latitude, place.longitude),
            zoom: 14.5,
          ),
          zoomControlsEnabled: false,
          myLocationButtonEnabled: false,
          tiltGesturesEnabled: false,
          rotateGesturesEnabled: false,
          scrollGesturesEnabled: false,
          zoomGesturesEnabled: false,
          markers: {
            Marker(
              markerId: MarkerId(place.id),
              position: LatLng(place.latitude, place.longitude),
              infoWindow: InfoWindow(title: place.name),
            ),
          },
        ),
      ),
    );
  }
}
