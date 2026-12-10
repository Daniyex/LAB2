import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'catalogue_model.dart';
import 'country.dart';
import 'country_detail_screen.dart';
import '../../core/widgets/async_state_view.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});
  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Explore countries')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search country or region',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () => model.load(query: _search.text),
                  icon: const Icon(Icons.arrow_forward),
                ),
              ),
              onSubmitted: (value) => model.load(query: value),
            ),
          ),
          Expanded(
            child: AsyncStateView<Country>(
              loading: model.loading,
              error: model.error,
              items: model.countries,
              stale: model.stale,
              onRetry: model.load,
              emptyMessage: 'No countries found. Try another search.',
              itemBuilder: (context, country) => ListTile(
                leading: Text(country.flag.isEmpty ? '🌍' : '🏳️',
                    style: const TextStyle(fontSize: 28)),
                title: Text(country.name),
                subtitle: Text('${country.region} • ${country.capital}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => CountryDetailScreen(country: country)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
