import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format/travel_format.dart';
import '../destinations/destination.dart';
import '../destinations/destinations_model.dart';
import 'trip.dart';
import 'trip_route_preview.dart';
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
  int? _rating;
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
    _rating = existing?.rating;

    _countryController = TextEditingController(
      text: existing?.countryName ?? dest?.name.common ?? '',
    );
    _budgetController = TextEditingController(
      text: existing == null ? '1500' : existing.budget.toStringAsFixed(0),
    );
    _startController = TextEditingController(text: formatShortDate(_startDate));
    _endController = TextEditingController(text: formatShortDate(_endDate));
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

  void _onFieldChanged() {
    setState(() => _dirty = true);
  }

  void _applyDurationDays(int days) {
    setState(() {
      _dirty = true;
      _endDate = _startDate.add(Duration(days: days));
      _endController.text = formatShortDate(_endDate);
    });
    _formKey.currentState?.validate();
  }

  Future<void> _pickDestination() async {
    final items = context.read<DestinationsModel>().items;
    if (items.isEmpty) return;
    final selected = await showModalBottomSheet<Destination>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => _DestinationPickerSheet(items: items),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _dirty = true;
      _countryController.text = selected.name.common;
      _countryCode = selected.code;
      _flagUrl = selected.flags.png;
    });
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
        _startController.text = formatShortDate(picked);
      } else {
        _endDate = picked;
        _endController.text = formatShortDate(picked);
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
      rating: _status == TripStatus.completed ? _rating : null,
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

  void _setDeparture(String value) => setState(() {
    _departureCity = value;
    _dirty = true;
  });

  void _setTripType(TripType value) => setState(() {
    _tripType = value;
    _dirty = true;
  });

  void _setStatus(TripStatus value) => setState(() {
    _status = value;
    if (value != TripStatus.completed) _rating = null;
    _dirty = true;
  });

  void _setRating(int value) => setState(() {
    _rating = _rating == value ? null : value;
    _dirty = true;
  });

  Widget _buildPreview() => TripRoutePreview(
    departureCity: _departureCity,
    destinationName: _countryController.text,
    destinationCode: _countryCode,
    startDate: _startDate,
    endDate: _endDate,
    tripType: _tripType,
    budgetText: _budgetController.text,
  );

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
              _buildPreview(),
              const SizedBox(height: 16),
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
                rating: _rating,
                startDate: _startDate,
                endDate: _endDate,
                onChanged: _onFieldChanged,
                onPickDestination: () => unawaited(_pickDestination()),
                onDepartureChanged: _setDeparture,
                onTripTypeChanged: _setTripType,
                onStatusChanged: _setStatus,
                onRatingChanged: _setRating,
                onPickStart: () => unawaited(_pickDate(isStart: true)),
                onPickEnd: () => unawaited(_pickDate(isStart: false)),
                onDurationPreset: _applyDurationDays,
              ),
              const SizedBox(height: 20),
              _SaveTripButton(saving: saving, onSave: () => unawaited(_save())),
            ],
          ),
        ),
      ),
    );
  }
}

class _DestinationPickerSheet extends StatelessWidget {
  const _DestinationPickerSheet({required this.items});

  final List<Destination> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Pick a destination',
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: items.length,
              itemBuilder: (ctx, i) {
                final d = items[i];
                return ListTile(
                  title: Text(d.name.common),
                  subtitle: Text(
                    d.capital == null ? d.region : '${d.capital} • ${d.region}',
                  ),
                  trailing: Text(
                    d.code,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => Navigator.of(ctx).pop(d),
                );
              },
            ),
          ),
        ],
      ),
    );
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
    required this.rating,
    required this.startDate,
    required this.endDate,
    required this.onChanged,
    required this.onPickDestination,
    required this.onDepartureChanged,
    required this.onTripTypeChanged,
    required this.onStatusChanged,
    required this.onRatingChanged,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onDurationPreset,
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
  final int? rating;
  final DateTime startDate;
  final DateTime endDate;
  final VoidCallback onChanged;
  final VoidCallback onPickDestination;
  final ValueChanged<String> onDepartureChanged;
  final ValueChanged<TripType> onTripTypeChanged;
  final ValueChanged<TripStatus> onStatusChanged;
  final ValueChanged<int> onRatingChanged;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final ValueChanged<int> onDurationPreset;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: countryController,
          onChanged: (_) => onChanged(),
          decoration: InputDecoration(
            labelText: 'Destination country',
            suffixIcon: IconButton(
              tooltip: 'Pick destination',
              onPressed: onPickDestination,
              icon: const Icon(Icons.public_outlined),
            ),
          ),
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
        const SizedBox(height: 14),
        _TripTypeSelector(selected: tripType, onSelected: onTripTypeChanged),
        const SizedBox(height: 12),
        _TripStatusSelector(selected: status, onSelected: onStatusChanged),
        if (status == TripStatus.completed) ...[
          const SizedBox(height: 12),
          _RatingPicker(rating: rating, onSelected: onRatingChanged),
        ],
        const SizedBox(height: 14),
        _DateFieldsRow(
          startController: startController,
          endController: endController,
          startDate: startDate,
          endDate: endDate,
          onPickStart: onPickStart,
          onPickEnd: onPickEnd,
          onDurationPreset: onDurationPreset,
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

class _TripTypeSelector extends StatelessWidget {
  const _TripTypeSelector({required this.selected, required this.onSelected});

  final TripType selected;
  final ValueChanged<TripType> onSelected;

  static IconData _iconFor(TripType type) {
    return switch (type) {
      TripType.tour => Icons.tour_outlined,
      TripType.cruise => Icons.directions_boat_outlined,
      TripType.solo => Icons.hiking_outlined,
      TripType.business => Icons.work_outline,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Trip type', style: theme.textTheme.bodySmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final type in TripType.values)
              ChoiceChip(
                avatar: Icon(_iconFor(type), size: 16),
                label: Text(type.label),
                selected: selected == type,
                showCheckmark: false,
                onSelected: (_) => onSelected(type),
              ),
          ],
        ),
      ],
    );
  }
}

class _TripStatusSelector extends StatelessWidget {
  const _TripStatusSelector({required this.selected, required this.onSelected});

  final TripStatus selected;
  final ValueChanged<TripStatus> onSelected;

  static IconData _iconFor(TripStatus status) {
    return switch (status) {
      TripStatus.planned => Icons.event_note_outlined,
      TripStatus.booked => Icons.check_circle_outline,
      TripStatus.completed => Icons.flag_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Status', style: theme.textTheme.bodySmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final status in TripStatus.values)
              ChoiceChip(
                avatar: Icon(_iconFor(status), size: 16),
                label: Text(status.label),
                selected: selected == status,
                showCheckmark: false,
                onSelected: (_) => onSelected(status),
              ),
          ],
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
    required this.onDurationPreset,
  });

  final TextEditingController startController;
  final TextEditingController endController;
  final DateTime startDate;
  final DateTime endDate;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final ValueChanged<int> onDurationPreset;

  @override
  Widget build(BuildContext context) {
    final diffDays = DateTime(endDate.year, endDate.month, endDate.day)
        .difference(DateTime(startDate.year, startDate.month, startDate.day))
        .inDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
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
                validator: (_) =>
                    diffDays < 0 ? 'Must be on or after start' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _DurationPresetsRow(selectedDays: diffDays, onPreset: onDurationPreset),
      ],
    );
  }
}

class _DurationPresetsRow extends StatelessWidget {
  const _DurationPresetsRow({
    required this.selectedDays,
    required this.onPreset,
  });

  final int selectedDays;
  final ValueChanged<int> onPreset;

  static const _presets = [3, 7, 14];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final days in _presets)
          ChoiceChip(
            label: Text('${days}d'),
            selected: selectedDays == days,
            showCheckmark: false,
            visualDensity: VisualDensity.compact,
            onSelected: (_) => onPreset(days),
          ),
      ],
    );
  }
}

class _RatingPicker extends StatelessWidget {
  const _RatingPicker({required this.rating, required this.onSelected});

  final int? rating;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Trip rating', style: theme.textTheme.bodySmall),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var star = 1; star <= 5; star++)
              IconButton(
                tooltip: '$star of 5',
                visualDensity: VisualDensity.compact,
                onPressed: () => onSelected(star),
                icon: Icon(
                  (rating ?? 0) >= star ? Icons.star : Icons.star_border,
                  color: (rating ?? 0) >= star
                      ? const Color(0xFFF59E0B)
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
