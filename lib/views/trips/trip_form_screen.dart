import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../core/validators.dart';
import '../../models/trip.dart';
import '../../viewmodels/trip_view_model.dart';

/// Create a new trip, or edit one when [trip] is provided.
class TripFormScreen extends StatefulWidget {
  final Trip? trip;
  const TripFormScreen({super.key, this.trip});

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _budget;
  late final TextEditingController _notes;
  DateTimeRange? _range;
  bool _dateError = false;
  bool _saving = false;

  bool get _editing => widget.trip != null;

  @override
  void initState() {
    super.initState();
    final t = widget.trip;
    _title = TextEditingController(text: t?.title ?? '');
    _budget = TextEditingController(
        text: (t != null && t.budget > 0) ? t.budget.toStringAsFixed(0) : '');
    _notes = TextEditingController(text: t?.notes ?? '');
    if (t != null) _range = DateTimeRange(start: t.startDate, end: t.endDate);
  }

  @override
  void dispose() {
    _title.dispose();
    _budget.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      initialDateRange: _range,
    );
    if (picked != null) {
      setState(() {
        _range = picked;
        _dateError = false;
      });
    }
  }

  Future<void> _save() async {
    final valid = _formKey.currentState!.validate();
    setState(() => _dateError = _range == null);
    if (!valid || _range == null) return;

    setState(() => _saving = true);
    final vm = context.read<TripViewModel>();
    final budget = double.tryParse(_budget.text.trim()) ?? 0;
    final base = widget.trip ??
        Trip(
          id: '',
          title: '',
          startDate: _range!.start,
          endDate: _range!.end,
        );
    final trip = base.copyWith(
      title: _title.text.trim(),
      notes: _notes.text.trim(),
      startDate: _range!.start,
      endDate: _range!.end,
      budget: budget,
    );
    await vm.saveTrip(trip);
    if (!mounted) return;
    Navigator.of(context).pop();
    showSnack(context, _editing ? 'Trip updated' : 'Trip created');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit trip' : 'New trip')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Trip name',
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                  validator: (v) => Validators.required(v, 'Trip name'),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickDates,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Dates',
                      prefixIcon: const Icon(Icons.date_range),
                      errorText: _dateError ? 'Choose your travel dates' : null,
                    ),
                    child: Text(_range == null
                        ? 'Select start and end date'
                        : '${formatDate(_range!.start)} - ${formatDate(_range!.end)}'),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _budget,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Budget (LKR) - optional',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? null : Validators.amount(v),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notes,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes - optional',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_editing ? 'Save changes' : 'Create trip'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
