import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../destinations/destination.dart';
import 'trip.dart';
import 'trip_repository.dart';

class TripsModel extends ChangeNotifier {
  TripsModel(this._repo, {this.onUnauthorized});

  final TripRepository _repo;
  final VoidCallback? onUnauthorized;

  List<Trip> _items = const [];
  bool _loading = false;
  bool _saving = false;
  String? _error;
  TripStatus? _statusFilter;

  List<Trip> get items => _items;
  bool get loading => _loading;
  bool get saving => _saving;
  String? get error => _error;
  TripStatus? get statusFilter => _statusFilter;

  List<Trip> get filteredItems {
    final filter = _statusFilter;
    if (filter == null) return _items;
    return _items.where((t) => t.status == filter).toList();
  }

  double get totalBudget => _items.fold(0, (sum, t) => sum + t.budget);

  int get plannedCount =>
      _items.where((t) => t.status == TripStatus.planned).length;

  Trip? get nextUpcomingTrip {
    final upcoming = _items.where((t) => t.isUpcoming).toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  int tripCountForCountry(String code) {
    final upper = code.toUpperCase();
    return _items.where((t) => t.countryCode.toUpperCase() == upper).length;
  }

  Trip enrichWithDestination(Trip trip, List<Destination> destinations) {
    if (trip.flagUrl.isNotEmpty) return trip;
    final upper = trip.countryCode.toUpperCase();
    for (final d in destinations) {
      if (d.code.toUpperCase() == upper) {
        return trip.copyWith(
          countryName: trip.countryName.isEmpty ? d.name.common : null,
          flagUrl: d.flags.png,
        );
      }
    }
    return trip;
  }

  void setStatusFilter(TripStatus? status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _repo.getAll();
      _error = null;
    } on UnauthorizedException {
      _error = const UnauthorizedException().userMessage;
      onUnauthorized?.call();
    } on ApiException catch (e) {
      _error = e.userMessage;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Trip?> createTrip(Trip draft) async {
    _saving = true;
    _error = null;
    notifyListeners();

    try {
      final created = await _repo.create(draft);
      _items = [created, ..._items];
      return created;
    } on UnauthorizedException {
      _error = const UnauthorizedException().userMessage;
      onUnauthorized?.call();
      return null;
    } on ApiException catch (e) {
      _error = e.userMessage;
      return null;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<Trip?> updateTrip(Trip trip) async {
    _saving = true;
    _error = null;
    notifyListeners();

    try {
      final updated = await _repo.update(trip);
      _items = _items.map((t) => t.id == updated.id ? updated : t).toList();
      return updated;
    } on UnauthorizedException {
      _error = const UnauthorizedException().userMessage;
      onUnauthorized?.call();
      return null;
    } on ApiException catch (e) {
      _error = e.userMessage;
      return null;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteTrip(String id) async {
    _saving = true;
    _error = null;
    notifyListeners();

    try {
      await _repo.delete(id);
      _items = _items.where((t) => t.id != id).toList();
      return true;
    } on UnauthorizedException {
      _error = const UnauthorizedException().userMessage;
      onUnauthorized?.call();
      return false;
    } on ApiException catch (e) {
      _error = e.userMessage;
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
