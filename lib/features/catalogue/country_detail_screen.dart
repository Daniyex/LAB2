import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../collection/trip.dart';
import '../collection/trip_form_screen.dart';
import 'country.dart';

class CountryDetailScreen extends StatelessWidget {
  const CountryDetailScreen({super.key, required this.country});
  final Country country;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(country.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(country.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          _row('Country code', country.code),
          _row('Region', country.region),
          _row('Capital', country.capital),
          _row('Population', country.population.toString()),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await launchUrl(Uri.parse(country.mapsUrl),
                  mode: LaunchMode.externalApplication);
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Could not open link')));
              }
            },
            icon: const Icon(Icons.map),
            label: const Text('Open map'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TripFormScreen(
                  initial: Trip(
                    id: '',
                    countryName: country.name,
                    countryCode: country.code,
                    startDate: DateTime.now(),
                    endDate: DateTime.now().add(const Duration(days: 2)),
                    budget: 500,
                    notes: '',
                    rating: 0,
                    status: 'Planned',
                  ),
                ),
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Add to my trips'),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => ListTile(
        title: Text(label),
        subtitle: Text(value),
      );
}
