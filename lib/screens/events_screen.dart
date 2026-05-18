import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/firestore_service.dart';
import '../widgets/common_widgets.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 4, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return DefaultTabController(
      length: 4,
      child: StreamBuilder(
        stream: uid == null ? Stream.value(null) : FirestoreService.instance.streamUserProfile(uid),
        builder: (context, profileSnapshot) {
          final isAdmin = profileSnapshot.data?.isAdmin ?? false;
          return Scaffold(
            appBar: AppBar(
              title: const Text('Events in Taraz 🎉'),
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: Theme.of(context).colorScheme.secondary,
                tabs: const [
                  Tab(text: 'All'),
                  Tab(text: 'Concerts'),
                  Tab(text: 'Festivals'),
                  Tab(text: 'Exhibitions'),
                ],
              ),
            ),
            floatingActionButton: isAdmin
                ? FloatingActionButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EventFormScreen()),
                      );
                    },
                    child: const Icon(Icons.add),
                  )
                : null,
            body: TabBarView(
              controller: _tabController,
              children: const [
                _EventsTab(category: 'all'),
                _EventsTab(category: 'concert'),
                _EventsTab(category: 'festival'),
                _EventsTab(category: 'exhibition'),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EventsTab extends StatelessWidget {
  const _EventsTab({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<EventItem>>(
      stream: FirestoreService.instance.streamEvents(category: category),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const AppErrorState(message: 'Unable to load events right now.');
        }
        if (!snapshot.hasData) {
          return const AppLoadingState(label: 'Loading events...');
        }
        final events = snapshot.data!;
        if (events.isEmpty) {
          return const AppEmptyState(
            icon: Icons.event_busy_outlined,
            message: 'No events match this filter yet.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: events.length,
          separatorBuilder: (context, index) => const SizedBox(height: 18),
          itemBuilder: (context, index) {
            final event = events[index];
            return EventCard(
              event: event,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)),
                );
              },
            );
          },
        );
      },
    );
  }
}
