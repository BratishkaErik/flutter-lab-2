import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'destination.dart';
import 'destination_repository.dart';

class DestinationsModel extends ChangeNotifier {
  DestinationsModel(this._repo, {this.onUnauthorized, String? initialRegion})
    : _selectedRegion = initialRegion;

  final DestinationRepository _repo;
  final VoidCallback? onUnauthorized;

  List<Destination> _items = const [];
  bool _loading = false;
  String? _error;
  bool _fromCache = false;
  DateTime? _cachedAt;
  String? _selectedRegion;
  String _searchQuery = '';
  Timer? _debounce;
  int _requestId = 0;
  bool _disposed = false;

  List<Destination> get items => _items;
  bool get loading => _loading;
  String? get error => _error;
  bool get fromCache => _fromCache;
  DateTime? get cachedAt => _cachedAt;
  String? get selectedRegion => _selectedRegion;
  String get searchQuery => _searchQuery;

  Future<void> load() async {
    final trimmed = _searchQuery.trim();
    if (trimmed.isNotEmpty) {
      await _fetch(() => _repo.searchByName(trimmed));
      return;
    }
    final region = _selectedRegion;
    if (region != null && region.isNotEmpty) {
      await _fetch(() => _repo.getByRegion(region));
      return;
    }
    await _fetch(_repo.getAll);
  }

  Future<void> selectRegion(String? region) async {
    final normalized = (region == null || region.isEmpty) ? null : region;
    _selectedRegion = normalized;
    _searchQuery = '';
    _debounce?.cancel();
    await load();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      unawaited(load());
    });
    notifyListeners();
  }

  Future<void> searchNow(String query) async {
    _searchQuery = query;
    _debounce?.cancel();
    await load();
  }

  Future<void> _fetch(Future<DestinationsResult> Function() loader) async {
    final currentId = ++_requestId;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await loader();
      if (_disposed || currentId != _requestId) return;
      _items = result.items;
      _fromCache = result.fromCache;
      _cachedAt = result.cachedAt;
      _error = null;
    } on UnauthorizedException {
      if (_disposed || currentId != _requestId) return;
      _error = const UnauthorizedException().userMessage;
      onUnauthorized?.call();
    } on ApiException catch (e) {
      if (_disposed || currentId != _requestId) return;
      _error = e.userMessage;
    } finally {
      if (!_disposed && currentId == _requestId) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
