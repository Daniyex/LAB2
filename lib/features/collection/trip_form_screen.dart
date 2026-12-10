// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'trip.dart';
import 'trips_model.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.initial});
  final Trip? initial;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _country;
  late final TextEditingController _code;
  late final TextEditingController _budget;
  late final TextEditingController _notes;
  late DateTime _start;
  late DateTime _end;
  late String _status;
  bool _dirty = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final trip = widget.initial;
    _country = TextEditingController(text: trip?.countryName ?? '');
    _code = TextEditingController(text: trip?.countryCode ?? '');
    _budget = TextEditingController(text: trip?.budget.toString() ?? '');
    _notes = TextEditingController(text: trip?.notes ?? '');
    _start = trip?.startDate ?? DateTime.now();
    _end = trip?.endDate ?? DateTime.now().add(const Duration(days: 1));
    _status = trip?.status ?? 'Planned';
    for (final controller in [_country, _code, _budget, _notes]) {
      controller.addListener(() => _dirty = true);
    }
  }

  @override
  void dispose() {
    _country.dispose();
    _code.dispose();
    _budget.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<bool> _confirmLeave() async {
    if (!_dirty || _saving) return true;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text('Your unsaved changes will be lost.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Stay')),
              FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Discard')),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final shouldLeave = await _confirmLeave();

        if (!context.mounted) return;

        if (shouldLeave) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
            title: Text(widget.initial?.id.isNotEmpty == true
                ? 'Edit trip'
                : 'New trip')),
        body: Form(
          key: _key,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _country,
                decoration: const InputDecoration(labelText: 'Country'),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Country is required'
                    : null,
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                controller: _code,
                decoration: const InputDecoration(labelText: 'Country code'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Code is required' : null,
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                controller: _budget,
                decoration: const InputDecoration(labelText: 'Budget (USD)'),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    double.tryParse(v ?? '') == null || double.parse(v!) < 0
                        ? 'Enter a valid budget'
                        : null,
                textInputAction: TextInputAction.next,
              ),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const ['Planned', 'Visited', 'Cancelled']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() {
                  _status = v ?? 'Planned';
                  _dirty = true;
                }),
              ),
              ListTile(
                title: const Text('Start date'),
                subtitle: Text(_start.toLocal().toString().split(' ').first),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final value = await showDatePicker(
                    context: context,
                    initialDate: _start,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (value != null)
                    setState(() {
                      _start = value;
                      _dirty = true;
                    });
                },
              ),
              ListTile(
                title: const Text('End date'),
                subtitle: Text(_end.toLocal().toString().split(' ').first),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final value = await showDatePicker(
                    context: context,
                    initialDate: _end,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (value != null)
                    setState(() {
                      _end = value;
                      _dirty = true;
                    });
                },
              ),
              TextFormField(
                controller: _notes,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const CircularProgressIndicator()
                    : const Text('Save trip'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    if (_end.isBefore(_start)) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('End date must be after start date')));
      return;
    }
    setState(() => _saving = true);
    final old = widget.initial;
    final trip = Trip(
      id: old?.id ?? '',
      countryName: _country.text.trim(),
      countryCode: _code.text.trim(),
      startDate: _start,
      endDate: _end,
      budget: double.parse(_budget.text),
      notes: _notes.text.trim(),
      rating: old?.rating ?? 0,
      status: _status,
    );
    try {
      await context.read<TripsModel>().save(trip);
      if (mounted) Navigator.pop(context, trip);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Could not save trip. Check connection and server URL.')));
      }
    } finally {
      if (mounted)
        setState(() {
          _saving = false;
          _dirty = false;
        });
    }
  }
}
