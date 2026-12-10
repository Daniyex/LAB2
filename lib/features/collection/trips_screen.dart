import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'trip.dart';
import 'trip_form_screen.dart';
import 'trips_model.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TripsModel>();
    if (model.loading && model.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (model.error != null && model.items.isEmpty) {
      return Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(model.error!),
        FilledButton(onPressed: model.load, child: const Text('Retry')),
      ]));
    }
    if (model.items.isEmpty) {
      return Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('No trips yet. Add your first trip!'),
        FilledButton(
            onPressed: () => _openForm(context), child: const Text('Add trip')),
      ]));
    }
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: DropdownButton<String>(
              value: model.filter,
              items: const ['All', 'Planned', 'Visited', 'Cancelled']
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) {
                if (v != null) model.setFilter(v);
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: model.load,
              child: ListView.builder(
                itemCount: model.filteredItems.length,
                itemBuilder: (context, index) {
                  final trip = model.filteredItems[index];
                  return Dismissible(
                    key: ValueKey(trip.id),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) => _confirmDelete(context),
                    onDismissed: (_) async {
                      try {
                        await model.remove(trip.id);
                      } catch (_) {}
                    },
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    child: ListTile(
                      title: Text(trip.countryName),
                      subtitle: Text(
                          '${trip.status} • ${trip.durationDays} days • \$${trip.budget.toStringAsFixed(0)}'),
                      onTap: () => _openForm(context, trip),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: model.loading
                            ? null
                            : () async {
                                if (await _confirmDelete(context)) {
                                  try {
                                    await model.remove(trip.id);
                                  } catch (_) {}
                                }
                              },
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: model.loading ? null : () => _openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete trip?'),
          content: const Text('This action cannot be undone.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete')),
          ],
        ),
      ) ??
      false;

  Future<void> _openForm(BuildContext context, [Trip? trip]) async {
    await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TripFormScreen(initial: trip),
        ));
  }
}
