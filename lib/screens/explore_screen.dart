import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/event_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/loading_view.dart';
import 'event_details_screen.dart';
import 'formulaire_screen.dart';
import '../models/event.dart';
import '../widgets/category_filter.dart';
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Consumer<EventProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.events.isEmpty) {
            return const LoadingView(message: 'Chargement des événements…');
          }

          if (provider.errorMessage != null && provider.events.isEmpty) {
            return ErrorView(
              message: provider.errorMessage!,
              onRetry: provider.loadEvents,
            );
          }

          final events = provider.filteredEvents;

          return RefreshIndicator(
            onRefresh: provider.loadEvents,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              children: [
                Text(
                  'All Events',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${events.length} events on campus',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                const CategoryFilter(),
                const SizedBox(height: 16),
                if (events.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'Aucun événement dans cette catégorie',
                        style: textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                const TextField(
                  decoration: InputDecoration(
                    hintText: 'Search events',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 16),
                for (final event in events)
                  EventCard(
                    event: event,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EventDetailsScreen(event: event),
                        ),
                      );
                    },
                    isFavorite: provider.isFavorite(event.id),
                    onFavoriteToggle: () => provider.toggleFavorite(event.id),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'explore_fab',
        onPressed: () async {
          final created = await Navigator.push<Event>(
            context,
            MaterialPageRoute(builder: (_) => const FormulaireScreen()),
          );
          if (created != null && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Événement « ${created.title} » créé')),
            );
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add event'),
      ),
    );
  }
}