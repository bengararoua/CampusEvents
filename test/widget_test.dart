import 'package:campusevents/data/donnees_fictives.dart' as data;
import 'package:campusevents/models/event.dart';
import 'package:campusevents/providers/event_provider.dart';
import 'package:campusevents/providers/reglages_model.dart';
import 'package:campusevents/screens/explore_screen.dart';
import 'package:campusevents/screens/favorites_screen.dart';
import 'package:campusevents/services/api_service.dart';
import 'package:campusevents/services/event_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeEventService extends EventService {
  @override
  Future<List<Event>> fetchEvents() async => data.events;
}

class _OfflineApiService extends ApiService {
  @override
  Future<List<Event>> fetchEvents() async {
    throw Exception('Offline in widget test');
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Recherche par nom dans Explore filtre les événements', (
    WidgetTester tester,
  ) async {
    final provider = EventProvider(
      service: _FakeEventService(),
      api: _OfflineApiService(),
    );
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

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Flutter & Mobile Dev Bootcamp'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Flutter & Mobile Dev Bootcamp'), findsOneWidget);
  });

  testWidgets('Favoris et inscriptions sont persistés avec SharedPreferences', (
    WidgetTester tester,
  ) async {
    final provider = EventProvider(
      service: _FakeEventService(),
      api: _OfflineApiService(),
    );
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

    // L'événement d'id 1 n'est pas dans les favoris initiaux (2, 3, 4)
    final eventToFavorite = data.events.firstWhere((e) => e.id == 1);
    provider.toggleFavorite(eventToFavorite.id);
    provider.register(eventToFavorite);
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    final savedFavs = prefs.getStringList('campusevents_favorite_ids') ?? [];
    final savedRegs = prefs.getString('campusevents_registrations_json') ?? '';

    expect(savedFavs, contains('1'));
    expect(savedRegs, contains('"eventId":1'));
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