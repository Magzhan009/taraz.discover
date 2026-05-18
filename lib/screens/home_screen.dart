import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/event_card.dart';
import '../widgets/place_card.dart';
import 'event_detail_screen.dart';
import 'place_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onOpenMapTab});

  final VoidCallback? onOpenMapTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _crossAxisCount(double width) {
    if (width < 400) {
      return 1;
    }
    if (width > 700) {
      return 3;
    }
    return 2;
  }

  double _placeCardExtent(double width) {
    if (width < 400) {
      return 320;
    }
    if (width > 700) {
      return 340;
    }
    return 330;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Taraz Discover 🧭'),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications are coming soon.')),
              );
            },
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.chip,
                child: Text(
                  (user.displayName ?? 'T').substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = _crossAxisCount(constraints.maxWidth);
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Explore the ancient Silk Road...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _search.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _search = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                    onChanged: (value) => setState(() => _search = value),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        final category = placeCategories[index];
                        return ChoiceChip(
                          label: Text(switch (category) {
                            'history' => '🏛 History',
                            'food' => '🍽 Food',
                            'nature' => '🌿 Nature',
                            'entertainment' => '🎭 Entertainment',
                            _ => 'All',
                          }),
                          selected: _selectedCategory == category,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        );
                      },
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 10),
                      itemCount: placeCategories.length,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppSectionHeader(
                    title: 'Popular Places',
                    actionLabel: 'See all',
                    onActionTap: widget.onOpenMapTab,
                  ),
                  const SizedBox(height: 18),
                  StreamBuilder<List<Place>>(
                    stream: FirestoreService.instance.streamPlaces(
                      category: _selectedCategory,
                      search: _search,
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const AppErrorState(
                          message: 'Something went wrong while loading places.',
                        );
                      }
                      if (!snapshot.hasData) {
                        return const SizedBox(
                          height: 250,
                          child: AppLoadingState(label: 'Loading places...'),
                        );
                      }
                      final places = snapshot.data!;
                      if (places.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 30),
                          child: AppEmptyState(
                            icon: Icons.travel_explore_outlined,
                            message:
                                'No places yet. Add the first destination from the plus button.',
                          ),
                        );
                      }
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 18,
                          crossAxisSpacing: 18,
                          mainAxisExtent: _placeCardExtent(
                            constraints.maxWidth,
                          ),
                        ),
                        itemCount: places.length,
                        itemBuilder: (context, index) {
                          final place = places[index];
                          return StreamBuilder<bool>(
                            stream: user == null
                                ? Stream.value(false)
                                : FirestoreService.instance.streamIsSaved(
                                    uid: user.uid,
                                    placeId: place.id,
                                  ),
                            builder: (context, savedSnapshot) {
                              return PlaceCard(
                                place: place,
                                isSaved: savedSnapshot.data ?? false,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PlaceDetailScreen(placeId: place.id),
                                    ),
                                  );
                                },
                                onSaveTap: user == null
                                    ? null
                                    : () => FirestoreService.instance
                                          .toggleSavedPlace(
                                            uid: user.uid,
                                            place: place,
                                          ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  const AppSectionHeader(title: 'Upcoming Events'),
                  const SizedBox(height: 18),
                  StreamBuilder<List<EventItem>>(
                    stream: FirestoreService.instance.streamEvents(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const AppErrorState(
                          message: 'Something went wrong while loading events.',
                        );
                      }
                      if (!snapshot.hasData) {
                        return const SizedBox(
                          height: 220,
                          child: AppLoadingState(label: 'Loading events...'),
                        );
                      }
                      final events = snapshot.data!;
                      if (events.isEmpty) {
                        return const AppEmptyState(
                          icon: Icons.event_busy_outlined,
                          message: 'No events have been posted yet.',
                        );
                      }
                      return SizedBox(
                        height: 360,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: events.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 16),
                          itemBuilder: (context, index) {
                            final event = events[index];
                            return EventCard(
                              compact: true,
                              event: event,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        EventDetailScreen(event: event),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
