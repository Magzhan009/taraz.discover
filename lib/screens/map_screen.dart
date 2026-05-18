import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/app_models.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(42.9, 71.36),
    zoom: 13,
  );

  GoogleMapController? _controller;
  String _selectedCategory = 'all';
  LatLng? _userLocation;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    final position = await LocationService.instance.getCurrentPosition();
    if (!mounted || position == null) {
      return;
    }
    setState(() {
      _userLocation = LatLng(position.latitude, position.longitude);
    });
  }

  double _markerHue(String category) {
    switch (category) {
      case 'history':
        return BitmapDescriptor.hueAzure;
      case 'food':
        return BitmapDescriptor.hueOrange;
      case 'nature':
        return BitmapDescriptor.hueGreen;
      case 'entertainment':
        return BitmapDescriptor.hueViolet;
      default:
        return BitmapDescriptor.hueRed;
    }
  }

  Future<void> _openDirections(Place place) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${place.latitude},${place.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _showPlaceSheet(Place place) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.42,
          minChildSize: 0.35,
          maxChildSize: 0.8,
          builder: (context, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 34),
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppNetworkImage(
                    imageUrl: place.imageUrl,
                    height: 210,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(place.name, style: Theme.of(context).textTheme.headlineMedium),
                      ),
                      RatingPill(rating: place.rating),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(place.description, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: AppTheme.terracotta),
                      const SizedBox(width: 8),
                      Expanded(child: Text(place.address)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => _openDirections(place),
                    child: const Text('Get Directions'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Map of Taraz')),
      body: Stack(
        children: [
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance.collection('places').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const AppLoadingState(label: 'Loading map markers...');
              }
              final places = snapshot.data!.docs.map(Place.fromDoc).where((place) {
                return _selectedCategory == 'all' || place.category == _selectedCategory;
              }).toList();

              final markers = places
                  .map(
                    (place) => Marker(
                      markerId: MarkerId(place.id),
                      position: LatLng(place.latitude, place.longitude),
                      icon: BitmapDescriptor.defaultMarkerWithHue(_markerHue(place.category)),
                      infoWindow: InfoWindow(
                        title: place.name,
                        snippet: categoryLabel(place.category),
                      ),
                      onTap: () => _showPlaceSheet(place),
                    ),
                  )
                  .toSet();

              if (_userLocation != null) {
                markers.add(
                  Marker(
                    markerId: const MarkerId('user-location'),
                    position: _userLocation!,
                    icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                    infoWindow: const InfoWindow(title: 'You are here'),
                  ),
                );
              }

              return GoogleMap(
                initialCameraPosition: _initialPosition,
                markers: markers,
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                onMapCreated: (controller) => _controller = controller,
              );
            },
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: placeCategories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final category = placeCategories[index];
                  return ChoiceChip(
                    label: Text(categoryLabel(category)),
                    selected: _selectedCategory == category,
                    onSelected: (_) => setState(() => _selectedCategory = category),
                  );
                },
              ),
            ),
          ),
          Positioned(
            bottom: 24,
            right: 16,
            child: FloatingActionButton.small(
              heroTag: 'taraz-map-focus',
              backgroundColor: Colors.white,
              onPressed: () => _controller?.animateCamera(
                CameraUpdate.newCameraPosition(_initialPosition),
              ),
              child: const Icon(Icons.center_focus_strong_rounded, color: AppTheme.navy),
            ),
          ),
        ],
      ),
    );
  }
}
