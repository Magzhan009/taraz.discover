import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> seedTarazDiscoverData() async {
  final firestore = FirebaseFirestore.instance;
  final seedUser = 'seed-admin';

  final places = <Map<String, dynamic>>[
    {
      'id': 'karakhan-mausoleum',
      'name': 'Karakhan Mausoleum',
      'category': 'history',
      'description':
          'An 11th-century Karakhanid monument in the historic heart of Taraz, celebrated for its brickwork and its role in the city’s medieval story.',
      'address': 'Karakhan Street, Taraz, Kazakhstan',
      'latitude': 42.8997,
      'longitude': 71.3632,
      'rating': 4.8,
      'openingHours': '09:00-18:00 daily',
      'era': '11th century Karakhanid architecture',
      'imageUrl':
          'https://upload.wikimedia.org/wikipedia/commons/8/8b/Mausoleum_of_Karakhan.jpg',
    },
    {
      'id': 'aisha-bibi-mausoleum',
      'name': 'Aisha Bibi Mausoleum',
      'category': 'history',
      'description':
          'One of Kazakhstan’s most admired Silk Road monuments, known for its carved terracotta tiles and the legend of Aisha Bibi.',
      'address': 'Aisha Bibi Village, near Taraz, Kazakhstan',
      'latitude': 42.8567,
      'longitude': 71.2934,
      'rating': 4.9,
      'openingHours': '09:00-19:00 daily',
      'era': '12th century Silk Road heritage',
      'imageUrl':
          'https://upload.wikimedia.org/wikipedia/commons/5/5e/Aisha_Bibi_mausoleum.jpg',
    },
    {
      'id': 'taraz-central-bazaar',
      'name': 'Taraz Central Bazaar',
      'category': 'food',
      'description':
          'A lively market packed with produce, spices, sweets, and everyday Taraz street life, making it one of the best spots to feel the city’s rhythm.',
      'address': 'Tole Bi Avenue area, Central Taraz, Kazakhstan',
      'latitude': 42.9012,
      'longitude': 71.3701,
      'rating': 4.6,
      'openingHours': '08:00-20:00 daily',
      'era': 'Modern local market district',
      'imageUrl':
          'https://images.unsplash.com/photo-1513639776629-7b61b0ac49cb?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'id': 'taraz-city-park',
      'name': 'Taraz City Park',
      'category': 'nature',
      'description':
          'A central green escape with walking paths, trees, family attractions, and shaded rest areas that locals use throughout the week.',
      'address': 'Abay Avenue, Taraz, Kazakhstan',
      'latitude': 42.9045,
      'longitude': 71.3656,
      'rating': 4.5,
      'openingHours': '06:00-23:00 daily',
      'era': 'Contemporary urban park',
      'imageUrl':
          'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'id': 'zhambyl-regional-theater',
      'name': 'Zhambyl Regional Theater',
      'category': 'entertainment',
      'description':
          'A major cultural venue in Taraz hosting performances, regional productions, concerts, and seasonal arts programming.',
      'address': 'Theater Square, Taraz, Kazakhstan',
      'latitude': 42.8989,
      'longitude': 71.3644,
      'rating': 4.7,
      'openingHours': '10:00-20:00 daily',
      'era': 'Modern cultural venue',
      'imageUrl':
          'https://images.unsplash.com/photo-1503095396549-807759245b35?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'id': 'zhambyl-museum',
      'name': 'Zhambyl Museum',
      'category': 'history',
      'description':
          'A regional museum collection introducing visitors to Zhambyl history, archaeology, ethnography, and the legacy of Taraz across the Silk Road.',
      'address': 'Tole Bi Street, Taraz, Kazakhstan',
      'latitude': 42.9003,
      'longitude': 71.3618,
      'rating': 4.6,
      'openingHours': '10:00-18:00 Tuesday-Sunday',
      'era': 'Regional museum and heritage collection',
      'imageUrl':
          'https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'id': 'taraz-ancient-city-ruins',
      'name': 'Taraz Ancient City Ruins',
      'category': 'history',
      'description':
          'Archaeological remains of ancient Taraz that help trace the city’s importance as a Silk Road trading and cultural crossroads.',
      'address': 'Archaeological Park, Taraz, Kazakhstan',
      'latitude': 42.8981,
      'longitude': 71.3695,
      'rating': 4.7,
      'openingHours': '09:00-18:00 daily',
      'era': 'Ancient and medieval Silk Road settlement',
      'imageUrl':
          'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'id': 'tekturmas-hill',
      'name': 'Tekturmas Hill',
      'category': 'nature',
      'description':
          'A scenic hilltop viewpoint above Taraz, popular for panoramic city views, sunset walks, and visits to nearby memorial and spiritual sites.',
      'address': 'Tekturmas Complex, Taraz, Kazakhstan',
      'latitude': 42.8935,
      'longitude': 71.3777,
      'rating': 4.8,
      'openingHours': '08:00-21:00 daily',
      'era': 'Historic hill and memorial complex',
      'imageUrl':
          'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'id': 'taraz-zoo',
      'name': 'Taraz Zoo',
      'category': 'entertainment',
      'description':
          'A family-friendly animal park with open-air exhibits, children’s areas, and a relaxed visit format popular with local residents.',
      'address': 'Zoo District, Taraz, Kazakhstan',
      'latitude': 42.9102,
      'longitude': 71.3569,
      'rating': 4.3,
      'openingHours': '09:00-19:00 daily',
      'era': 'Modern family attraction',
      'imageUrl':
          'https://images.unsplash.com/photo-1503919005314-30d93d07d823?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'id': 'central-mosque-of-taraz',
      'name': 'Central Mosque of Taraz',
      'category': 'history',
      'description':
          'A prominent city mosque and community landmark that blends worship, civic presence, and contemporary Islamic architecture.',
      'address': 'Central Taraz, Kazakhstan',
      'latitude': 42.9021,
      'longitude': 71.3587,
      'rating': 4.8,
      'openingHours': '05:00-22:00 daily',
      'era': 'Contemporary religious architecture',
      'imageUrl':
          'https://images.unsplash.com/photo-1564769625905-50e93615e769?auto=format&fit=crop&w=1200&q=80',
    },
  ];

  final events = <Map<String, dynamic>>[
    {
      'id': 'nauryz-square-festival',
      'title': 'Nauryz on Central Square',
      'description':
          'A colorful spring celebration with folk dance, dombra performances, yurts, local food stalls, and family activities in the city center.',
      'imageUrl':
          'https://images.unsplash.com/photo-1511578314322-379afb476865?auto=format&fit=crop&w=1200&q=80',
      'date': Timestamp.fromDate(DateTime(2026, 3, 22, 18)),
      'location': 'Taraz Central Square',
      'category': 'festival',
      'entryLabel': 'Free Entry',
    },
    {
      'id': 'folk-music-night',
      'title': 'Kazakh Folk Music Night',
      'description':
          'An evening concert featuring regional performers, traditional vocals, and dombra ensembles at one of Taraz’s main performance venues.',
      'imageUrl':
          'https://images.unsplash.com/photo-1501386761578-eac5c94b800a?auto=format&fit=crop&w=1200&q=80',
      'date': Timestamp.fromDate(DateTime(2026, 6, 14, 19, 30)),
      'location': 'Zhambyl Regional Theater',
      'category': 'concert',
      'entryLabel': '\$15 / ticket',
    },
    {
      'id': 'ancient-taraz-photo-exhibition',
      'title': 'Ancient Taraz Photo Exhibition',
      'description':
          'Historic photographs, archaeological visuals, and curated stories that trace how Taraz grew from Silk Road crossroads to modern city.',
      'imageUrl':
          'https://images.unsplash.com/photo-1518998053901-5348d3961a04?auto=format&fit=crop&w=1200&q=80',
      'date': Timestamp.fromDate(DateTime(2026, 7, 5, 16)),
      'location': 'Zhambyl Museum',
      'category': 'exhibition',
      'entryLabel': 'Free Entry',
    },
    {
      'id': 'open-air-crafts-fair',
      'title': 'Silk Road Crafts Fair',
      'description':
          'A weekend festival of handmade ceramics, textiles, jewelry, and regional food inspired by Taraz’s long trading heritage.',
      'imageUrl':
          'https://images.unsplash.com/photo-1523906630133-f6934a1ab2b9?auto=format&fit=crop&w=1200&q=80',
      'date': Timestamp.fromDate(DateTime(2026, 8, 9, 12)),
      'location': 'Tekturmas Hill Plaza',
      'category': 'festival',
      'entryLabel': 'Free Entry',
    },
    {
      'id': 'summer-park-concert',
      'title': 'Summer Park Concert Series',
      'description':
          'A relaxed outdoor concert with youth bands, acoustic sets, and evening food stands inside Taraz City Park.',
      'imageUrl':
          'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?auto=format&fit=crop&w=1200&q=80',
      'date': Timestamp.fromDate(DateTime(2026, 8, 21, 20)),
      'location': 'Taraz City Park Amphitheater',
      'category': 'concert',
      'entryLabel': 'From \$8',
    },
  ];

  for (final place in places) {
    final placeData = Map<String, dynamic>.from(place)..remove('id');
    await _upsertByField(
      collection: firestore.collection('places'),
      docId: place['id'] as String,
      lookupField: 'name',
      lookupValue: place['name'] as String,
      data: <String, dynamic>{...placeData, 'createdBy': seedUser},
    );
  }

  for (final event in events) {
    final eventData = Map<String, dynamic>.from(event)..remove('id');
    await _upsertByField(
      collection: firestore.collection('events'),
      docId: event['id'] as String,
      lookupField: 'title',
      lookupValue: event['title'] as String,
      data: <String, dynamic>{...eventData},
    );
  }
}

Future<void> seedPlacesIfEmpty() => seedTarazDiscoverData();

Future<void> _upsertByField({
  required CollectionReference<Map<String, dynamic>> collection,
  required String docId,
  required String lookupField,
  required String lookupValue,
  required Map<String, dynamic> data,
}) async {
  final exactDoc = collection.doc(docId);
  final exactSnapshot = await exactDoc.get();
  if (exactSnapshot.exists) {
    await exactDoc.set(data, SetOptions(merge: true));
    return;
  }

  final existingMatch = await collection
      .where(lookupField, isEqualTo: lookupValue)
      .limit(1)
      .get();
  if (existingMatch.docs.isNotEmpty) {
    await existingMatch.docs.first.reference.set(data, SetOptions(merge: true));
    return;
  }

  await exactDoc.set({
    ...data,
    'createdAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
}
