import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../destinations/destination.dart';
import 'trip.dart';
import 'trips_model.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.existing, this.initialDestination});

  final Trip? existing;
  final Destination? initialDestination;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  static const _departureCities = ['Almaty', 'Astana', 'Shymkent', 'Aktau'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _countryController;
  late final TextEditingController _budgetController;
  late final TextEditingController _startController;
  late final TextEditingController _endController;
  late final TextEditingController _notesController;

  late String _countryCode;
  late String _flagUrl;
  late String _departureCity;
  late TripType _tripType;
  late TripStatus _status;
  late DateTime _startDate;
  late DateTime _endDate;
  bool _dirty = false;
  bool _allowPop = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final dest = widget.initialDestination;
    final now = DateTime.now();
    _countryCode = existing?.countryCode ?? dest?.code ?? 'TR';
    _flagUrl = existing?.flagUrl ?? dest?.flags.png ?? '';
    _departureCity = existing?.departureCity ?? _departureCities.first;
    _tripType = existing?.tripType ?? TripType.tour;
    _status = existing?.status ?? TripStatus.planned;
    _startDate = existing?.startDate ?? now.add(const Duration(days: 14));
    _endDate = existing?.endDate ?? now.add(const Duration(days: 21));

    _countryController = TextEditingController(
      text: existing?.countryName ?? dest?.name.common ?? '',
    );
    _budgetController = TextEditingController(
      text: existing == null ? '1500' : existing.budget.toStringAsFixed(0),
    );
    _startController = TextEditingController(text: _formatDate(_startDate));
    _endController = TextEditingController(text: _formatDate(_endDate));
    _notesController = TextEditingController(text: existing?.notes ?? '');
  }

  @override
  void dispose() {
    _countryController.dispose();
    _budgetController.dispose();
    _startController.dispose();
    _endController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dirty = true;
      if (isStart) {
        _startDate = picked;
        _startController.text = _formatDate(picked);
      } else {
        _endDate = picked;
        _endController.text = _formatDate(picked);
      }
    });
    _formKey.currentState?.validate();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final draft = Trip(
      id: widget.existing?.id ?? '',
      countryCode: _countryCode,
      countryName: _countryController.text.trim(),
      flagUrl: _flagUrl,
      departureCity: _departureCity,
      tripType: _tripType,
      startDate: _startDate,
      endDate: _endDate,
      budget: double.parse(_budgetController.text.trim()),
      status: _status,
      rating: widget.existing?.rating,
      notes: _notesController.text.trim(),
    );

    final model = context.read<TripsModel>();
    final saved = widget.existing == null
        ? await model.createTrip(draft)
        : await model.updateTrip(draft);
    if (!mounted) return;
    if (saved != null) {
      setState(() => _allowPop = true);
      Navigator.of(context).pop(saved);
    } else if (model.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(model.error!)));
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Unsaved trip details will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _allowPop = true);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<TripsModel>().saving;
    final isEdit = widget.existing != null;
    return PopScope(
      canPop: _allowPop || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmDiscard());
      },
      child: Scaffold(
        appBar: AppBar(title: Text(isEdit ? 'Edit trip' : 'Plan a trip')),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _TripFormFields(
                countryController: _countryController,
                budgetController: _budgetController,
                startController: _startController,
                endController: _endController,
                notesController: _notesController,
                departureCity: _departureCity,
                departureCities: _departureCities,
                tripType: _tripType,
                status: _status,
                startDate: _startDate,
                endDate: _endDate,
                onChanged: _markDirty,
                onDepartureChanged: (v) => setState(() {
                  _departureCity = v;
                  _dirty = true;
                }),
                onTripTypeChanged: (v) => setState(() {
                  _tripType = v;
                  _dirty = true;
                }),
                onStatusChanged: (v) => setState(() {
                  _status = v;
                  _dirty = true;
                }),
                onPickStart: () => unawaited(_pickDate(isStart: true)),
                onPickEnd: () => unawaited(_pickDate(isStart: false)),
              ),
              const SizedBox(height: 20),
              _SaveTripButton(saving: saving, onSave: () => unawaited(_save())),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

class _SaveTripButton extends StatelessWidget {
  const _SaveTripButton({required this.saving, required this.onSave});

  final bool saving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: saving ? null : onSave,
      child: saving
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Text('Save trip'),
    );
  }
}

class _TripFormFields extends StatelessWidget {
  const _TripFormFields({
    required this.countryController,
    required this.budgetController,
    required this.startController,
    required this.endController,
    required this.notesController,
    required this.departureCity,
    required this.departureCities,
    required this.tripType,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.onChanged,
    required this.onDepartureChanged,
    required this.onTripTypeChanged,
    required this.onStatusChanged,
    required this.onPickStart,
    required this.onPickEnd,
  });

  final TextEditingController countryController;
  final TextEditingController budgetController;
  final TextEditingController startController;
  final TextEditingController endController;
  final TextEditingController notesController;
  final String departureCity;
  final List<String> departureCities;
  final TripType tripType;
  final TripStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final VoidCallback onChanged;
  final ValueChanged<String> onDepartureChanged;
  final ValueChanged<TripType> onTripTypeChanged;
  final ValueChanged<TripStatus> onStatusChanged;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: countryController,
          onChanged: (_) => onChanged(),
          decoration: const InputDecoration(labelText: 'Destination country'),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Enter a destination' : null,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: departureCities.contains(departureCity)
              ? departureCity
              : departureCities.first,
          decoration: const InputDecoration(labelText: 'Departure city'),
          items: [
            for (final city in departureCities)
              DropdownMenuItem(value: city, child: Text(city)),
          ],
          onChanged: (v) {
            if (v != null) onDepartureChanged(v);
          },
        ),
        const SizedBox(height: 12),
        _TypeAndStatusRow(
          tripType: tripType,
          status: status,
          onTripTypeChanged: onTripTypeChanged,
          onStatusChanged: onStatusChanged,
        ),
        const SizedBox(height: 12),
        _DateFieldsRow(
          startController: startController,
          endController: endController,
          startDate: startDate,
          endDate: endDate,
          onPickStart: onPickStart,
          onPickEnd: onPickEnd,
        ),
        const SizedBox(height: 12),
        _BudgetAndNotesFields(
          budgetController: budgetController,
          notesController: notesController,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _TypeAndStatusRow extends StatelessWidget {
  const _TypeAndStatusRow({
    required this.tripType,
    required this.status,
    required this.onTripTypeChanged,
    required this.onStatusChanged,
  });

  final TripType tripType;
  final TripStatus status;
  final ValueChanged<TripType> onTripTypeChanged;
  final ValueChanged<TripStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<TripType>(
            initialValue: tripType,
            decoration: const InputDecoration(labelText: 'Trip type'),
            items: [
              for (final t in TripType.values)
                DropdownMenuItem(value: t, child: Text(t.label)),
            ],
            onChanged: (v) {
              if (v != null) onTripTypeChanged(v);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<TripStatus>(
            initialValue: status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: [
              for (final s in TripStatus.values)
                DropdownMenuItem(value: s, child: Text(s.label)),
            ],
            onChanged: (v) {
              if (v != null) onStatusChanged(v);
            },
          ),
        ),
      ],
    );
  }
}

class _BudgetAndNotesFields extends StatelessWidget {
  const _BudgetAndNotesFields({
    required this.budgetController,
    required this.notesController,
    required this.onChanged,
  });

  final TextEditingController budgetController;
  final TextEditingController notesController;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: budgetController,
          onChanged: (_) => onChanged(),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Budget (USD)',
            prefixText: '\$ ',
          ),
          validator: (v) {
            final parsed = double.tryParse(v?.trim() ?? '');
            if (parsed == null || parsed <= 0) {
              return 'Enter a positive amount';
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: notesController,
          onChanged: (_) => onChanged(),
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Notes'),
        ),
      ],
    );
  }
}

class _DateFieldsRow extends StatelessWidget {
  const _DateFieldsRow({
    required this.startController,
    required this.endController,
    required this.startDate,
    required this.endDate,
    required this.onPickStart,
    required this.onPickEnd,
  });

  final TextEditingController startController;
  final TextEditingController endController;
  final DateTime startDate;
  final DateTime endDate;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: startController,
            readOnly: true,
            onTap: onPickStart,
            decoration: const InputDecoration(
              labelText: 'Start date',
              suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: endController,
            readOnly: true,
            onTap: onPickEnd,
            decoration: const InputDecoration(
              labelText: 'End date',
              suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
            ),
            validator: (_) {
              final startDay = DateTime(
                startDate.year,
                startDate.month,
                startDate.day,
              );
              final endDay = DateTime(endDate.year, endDate.month, endDate.day);
              if (endDay.isBefore(startDay)) {
                return 'Must be on or after start';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }
}
