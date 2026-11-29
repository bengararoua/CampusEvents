import 'package:campusevents/models/event.dart';
import 'package:campusevents/providers/event_provider.dart';
import 'package:campusevents/providers/reglages_model.dart';
import 'package:campusevents/screens/explore_screen.dart';
import 'package:campusevents/screens/favorites_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Event _makeEvent(int id, String title, String category) {
  return Event(
    id: id,
    title: title,
    description: 'Description pour $title',
    category: category,
    date: '2026-12-15',
    time: '09:00 AM',
    location: 'ISET Bizerte',
    organizer: 'Club Campus',
    capacity: 100,
    registered: 15,
    imageUrl: 'assets/images/ai_hackathon.jpg',
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Recherche par nom dans Explore filtre les événements', (
    WidgetTester tester,
  ) async {
    final provider = EventProvider();
    await provider.loadEvents();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<EventProvider>.value(value: provider),
          ChangeNotifierProvider(create: (_) => ReglagesModel()),
        ],
        child: const MaterialApp(home: ExploreScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final searchField = find.byType(TextField);
    expect(searchField, findsOneWidget);

    await tester.enterText(searchField, 'Robotics');
    await tester.pumpAndSettle();

    expect(find.text('Robotics Club Showcase & Sumo Battle'), findsOneWidget);
    expect(find.text('Flutter & Mobile Dev Bootcamp'), findsNothing);

    // Efface la recherche via le bouton clear
    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();

    expect(find.text('Flutter & Mobile Dev Bootcamp'), findsOneWidget);
  });

  testWidgets('Favoris et inscriptions sont persistés avec SharedPreferences', (
    WidgetTester tester,
  ) async {
    final provider = EventProvider();
    await provider.loadEvents();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<EventProvider>.value(value: provider),
          ChangeNotifierProvider(create: (_) => ReglagesModel()),
        ],
        child: const MaterialApp(home: FavoritesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final target = _makeEvent(2, 'UI/UX Campus Design Jam 2025', 'Competitions');
    provider.toggleFavorite(target.id);
    provider.register(target);
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    final savedFavs = prefs.getStringList('campusevents_favorite_ids') ?? [];
    final savedRegs = prefs.getString('campusevents_registrations_json') ?? '';

    expect(savedFavs, contains('2'));
    expect(savedRegs, contains('"eventId":2'));
  });

  testWidgets('Le thème sombre/clair est mémorisé avec SharedPreferences', (
    WidgetTester tester,
  ) async {
    final reglages = ReglagesModel();
    await reglages.charger();
    expect(reglages.sombre, isFalse);

    await reglages.basculerTheme();
    expect(reglages.sombre, isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('sombre'), isTrue);
  });
}