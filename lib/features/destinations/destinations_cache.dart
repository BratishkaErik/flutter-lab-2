import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'destination.dart';

typedef CachedDestinations = ({List<Destination> items, DateTime cachedAt});

class DestinationsCache {
  DestinationsCache({Future<Directory> Function()? directoryProvider})
    : _directoryProvider =
          directoryProvider ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directoryProvider;

  static const _fileName = 'destinations.json';

  Future<void> write(List<Destination> items) async {
    try {
      final dir = await _directoryProvider();
      final file = File('${dir.path}/$_fileName');
      final payload = {
        'cachedAt': DateTime.now().toUtc().toIso8601String(),
        'items': items.map((d) => d.toJson()).toList(),
      };
      await file.writeAsString(jsonEncode(payload));
    } on Object catch (e) {
      if (kDebugMode) {
        log('Cache write failed: $e', name: 'cache');
      }
    }
  }

  Future<CachedDestinations?> read() async {
    try {
      final dir = await _directoryProvider();
      final file = File('${dir.path}/$_fileName');
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return null;
      final cachedAt = DateTime.parse(decoded['cachedAt'] as String).toLocal();
      final rawItems = decoded['items'] as List<dynamic>;
      final items = rawItems
          .map((e) => Destination.fromJson(e as Map<String, dynamic>))
          .toList();
      return (items: items, cachedAt: cachedAt);
    } on Object catch (e) {
      if (kDebugMode) {
        log('Cache read failed: $e', name: 'cache');
      }
      return null;
    }
  }
}
