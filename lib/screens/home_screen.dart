import 'package:flutter/material.dart';
import '../services/app_service.dart';

class HomeScreen extends StatelessWidget {
  final AppService service;
  final VoidCallback onCreateTrip;

  const HomeScreen({
    super.key,
    required this.service,
    required this.onCreateTrip,
  });

  @override
  Widget build(BuildContext context) {
    final upcoming = service.sortedTrips
        .where((t) => t.startDate.isAfter(DateTime.now()))
        .toList();
    final next = upcoming.isEmpty ? null : upcoming.first;
    return Scaffold(
      appBar: AppBar(title: const Text('Trevora')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Text(
            'Plan smarter. Travel better.',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: next == null
                  ? Column(
                      children: [
                        const Icon(Icons.flight_takeoff, size: 48),
                        const SizedBox(height: 10),
                        const Text('No upcoming trip yet.'),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: onCreateTrip,
                          icon: const Icon(Icons.add),
                          label: const Text('Create trip'),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Next trip'),
                        Text(
                          next.name,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text('${next.city}, ${next.country}'),
                        Text(
                          '${next.startDate.difference(DateTime.now()).inDays + 1} days remaining',
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              stat(
                context,
                'Trips',
                '${service.trips.length}',
                Icons.luggage_outlined,
              ),
              stat(
                context,
                'Activities',
                '${service.itinerary.length}',
                Icons.event_note_outlined,
              ),
              stat(
                context,
                'Packed',
                '${service.packingItems.where((e) => e.isPacked).length}',
                Icons.checklist_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget stat(BuildContext c, String l, String v, IconData i) => Expanded(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(i),
            const SizedBox(height: 6),
            Text(
              v,
              style: Theme.of(
                c,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(l),
          ],
        ),
      ),
    ),
  );
}
