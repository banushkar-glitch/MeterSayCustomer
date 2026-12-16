import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';
import 'ride_service.dart';

enum LocationHistoryType {
  pickup,
  drop;

  String get apiValue => this == LocationHistoryType.pickup ? 'PICKUP' : 'DROP';

  static LocationHistoryType fromApiValue(String? raw) {
    return (raw?.toUpperCase() == 'DROP')
        ? LocationHistoryType.drop
        : LocationHistoryType.pickup;
  }
}

class LocationHistoryItem {
  final int? id;
  final LocationHistoryType type;
  final String locationName;
  final String address;
  final double latitude;
  final double longitude;
  final String source;
  final bool fromPreviousRide;
  final DateTime? lastUsedAt;

  const LocationHistoryItem({
    this.id,
    required this.type,
    required this.locationName,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.source = 'SEARCH',
    this.fromPreviousRide = false,
    this.lastUsedAt,
  });

  factory LocationHistoryItem.fromJson(Map<String, dynamic> json) {
    final String addr = (json['address'] ?? '').toString().trim();
    final String rawName = (json['locationName'] ?? '').toString().trim();
    final String resolvedName =
        rawName.isNotEmpty ? rawName : LocationHistoryService.deriveLocationName(addr);

    return LocationHistoryItem(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      type: LocationHistoryType.fromApiValue(json['type']?.toString()),
      locationName: resolvedName,
      address: addr,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      source: (json['source'] ?? 'SEARCH').toString(),
      fromPreviousRide: json['fromPreviousRide'] == true ||
          json['source']?.toString().toUpperCase() == 'RIDE' ||
          json['source']?.toString().toUpperCase() == 'BOTH',
      lastUsedAt: json['lastUsedAt'] != null
          ? DateTime.tryParse(json['lastUsedAt'].toString())
          : null,
    );
  }
}

class CombinedLocationHistoryResult {
  final List<LocationHistoryItem> items;
  final bool searchFailed;
  final bool ridesFailed;

  const CombinedLocationHistoryResult({
    required this.items,
    this.searchFailed = false,
    this.ridesFailed = false,
  });

  bool get hasAnyError => searchFailed || ridesFailed;
  bool get allFailed => searchFailed && ridesFailed;
  bool get allSucceeded => !searchFailed && !ridesFailed;
}

class _SourceFetchResult {
  final List<LocationHistoryItem> items;
  final bool failed;

  const _SourceFetchResult({required this.items, required this.failed});
}

class LocationHistoryService {
  static const double dedupeDistanceMeters = 50.0;

  static const Set<String> _placeholderAddresses = {
    'current location',
    'locating pickup point...',
    'fetching address...',
    'locating drop position...',
    'drop off location',
    'pickup address',
    'destination address',
  };

  final AuthService _authService;
  final RideService _rideService;

  LocationHistoryService({
    AuthService? authService,
    RideService? rideService,
  })  : _authService = authService ?? AuthService(),
        _rideService = rideService ?? RideService();

  static bool isValidLocation(String? address, double? latitude, double? longitude) {
    if (address == null || address.trim().isEmpty) return false;
    if (latitude == null || longitude == null || !latitude.isFinite || !longitude.isFinite) {
      return false;
    }
    if (latitude == 0.0 && longitude == 0.0) return false;
    return !_placeholderAddresses.contains(normalize(address));
  }

  static String deriveLocationName(String address, {String? explicitName}) {
    if (explicitName != null && explicitName.trim().isNotEmpty) {
      return explicitName.trim();
    }
    final trimmed = address.trim();
    final parts = trimmed.split(',');
    if (parts.length >= 3) {
      return '${parts[0].trim()}, ${parts[1].trim()}';
    }
    return trimmed;
  }

  static String normalize(String? value) {
    if (value == null) return '';
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Fetch and combine search history + completed ride history independently
  /// for the authenticated customer, exposing per-source error states.
  Future<CombinedLocationHistoryResult> getCombinedHistory(
    LocationHistoryType type,
  ) async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      return const CombinedLocationHistoryResult(
        items: [],
        searchFailed: true,
        ridesFailed: true,
      );
    }

    final results = await Future.wait([
      _fetchSearchHistory(type, token),
      _fetchCompletedRideHistory(type),
    ]);

    final searchResult = results[0];
    final ridesResult = results[1];

    final combined = combineAndDeduplicate(
      searchResult.items,
      ridesResult.items,
    );

    return CombinedLocationHistoryResult(
      items: combined,
      searchFailed: searchResult.failed,
      ridesFailed: ridesResult.failed,
    );
  }

  Future<List<LocationHistoryItem>> getHistory(LocationHistoryType type) async {
    final combined = await getCombinedHistory(type);
    return combined.items;
  }

  Future<_SourceFetchResult> _fetchSearchHistory(
    LocationHistoryType type,
    String token,
  ) async {
    try {
      final url = Uri.parse(
        '${ApiConfig.baseUrl}/customer/location-history?type=${type.apiValue}&includeRides=false',
      );
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final List<dynamic> decoded = jsonDecode(response.body);
        final items = decoded
            .whereType<Map<String, dynamic>>()
            .map(LocationHistoryItem.fromJson)
            .where((item) => isValidLocation(item.address, item.latitude, item.longitude))
            .toList();
        return _SourceFetchResult(items: items, failed: false);
      }
      debugPrint(
        'LocationHistoryService search history failed (${response.statusCode})',
      );
    } catch (e) {
      debugPrint('LocationHistoryService _fetchSearchHistory error ($type): $e');
    }
    return const _SourceFetchResult(items: [], failed: true);
  }

  Future<_SourceFetchResult> _fetchCompletedRideHistory(
    LocationHistoryType type,
  ) async {
    try {
      final res = await _rideService.getMyRides();
      if (res['success'] == true && res['data'] is List) {
        final items = extractFromRides(res['data'] as List<dynamic>, type);
        return _SourceFetchResult(items: items, failed: false);
      }
      debugPrint(
        'LocationHistoryService completed rides failed: ${res['message']}',
      );
    } catch (e) {
      debugPrint('LocationHistoryService _fetchCompletedRideHistory error ($type): $e');
    }
    return const _SourceFetchResult(items: [], failed: true);
  }

  /// Extract pickup or drop locations strictly from RIDE_COMPLETED rides.
  static List<LocationHistoryItem> extractFromRides(
    List<dynamic> rides,
    LocationHistoryType type, {
    int maxItems = 15,
  }) {
    final List<LocationHistoryItem> items = [];

    for (final raw in rides) {
      if (raw is! Map) continue;

      final String status = (raw['status'] ?? '').toString().trim().toUpperCase();
      if (status != 'RIDE_COMPLETED') {
        continue;
      }

      final String address = (type == LocationHistoryType.pickup
                  ? raw['pickupAddress']
                  : raw['dropAddress'])
              ?.toString()
              .trim() ??
          '';
      final dynamic rawLat =
          type == LocationHistoryType.pickup ? raw['pickupLatitude'] : raw['dropLatitude'];
      final dynamic rawLng =
          type == LocationHistoryType.pickup ? raw['pickupLongitude'] : raw['dropLongitude'];
      final double? lat = rawLat is num ? rawLat.toDouble() : null;
      final double? lng = rawLng is num ? rawLng.toDouble() : null;

      if (!isValidLocation(address, lat, lng)) continue;

      final DateTime? completedAt = raw['completedAt'] != null
          ? DateTime.tryParse(raw['completedAt'].toString())
          : null;
      final DateTime? createdAt = raw['createdAt'] != null
          ? DateTime.tryParse(raw['createdAt'].toString())
          : null;
      final DateTime? usedAt = completedAt ?? createdAt;

      items.add(LocationHistoryItem(
        type: type,
        locationName: deriveLocationName(address),
        address: address,
        latitude: lat!,
        longitude: lng!,
        source: 'RIDE',
        fromPreviousRide: true,
        lastUsedAt: usedAt,
      ));
    }

    items.sort((a, b) {
      if (a.lastUsedAt == null && b.lastUsedAt == null) return 0;
      if (a.lastUsedAt == null) return 1;
      if (b.lastUsedAt == null) return -1;
      return b.lastUsedAt!.compareTo(a.lastUsedAt!);
    });

    return deduplicate(items, maxItems: maxItems);
  }

  /// Combine search history and completed ride history, keeping the latest
  /// usage date, deduplicating by normalized address & proximity threshold,
  /// and preserving complete address and coordinates.
  static List<LocationHistoryItem> combineAndDeduplicate(
    List<LocationHistoryItem> searchItems,
    List<LocationHistoryItem> rideItems, {
    int maxItems = 15,
  }) {
    final List<LocationHistoryItem> all = [
      ...searchItems.where((i) => isValidLocation(i.address, i.latitude, i.longitude)),
      ...rideItems.where((i) => isValidLocation(i.address, i.latitude, i.longitude)),
    ];

    all.sort((a, b) {
      if (a.lastUsedAt == null && b.lastUsedAt == null) return 0;
      if (a.lastUsedAt == null) return 1;
      if (b.lastUsedAt == null) return -1;
      return b.lastUsedAt!.compareTo(a.lastUsedAt!);
    });

    return deduplicate(all, maxItems: maxItems);
  }

  static List<LocationHistoryItem> deduplicate(
    List<LocationHistoryItem> items, {
    int maxItems = 15,
  }) {
    final List<LocationHistoryItem> deduped = [];
    for (final item in items) {
      final int existingIdx = deduped.indexWhere((existing) => isSameLocation(existing, item));
      if (existingIdx >= 0) {
        final existing = deduped[existingIdx];
        final bool hasSearch = existing.source == 'SEARCH' ||
            existing.source == 'BOTH' ||
            item.source == 'SEARCH' ||
            item.source == 'BOTH';
        final bool hasRide = existing.fromPreviousRide ||
            item.fromPreviousRide ||
            existing.source == 'RIDE' ||
            existing.source == 'BOTH' ||
            item.source == 'RIDE' ||
            item.source == 'BOTH';
        final String mergedSource = (hasSearch && hasRide)
            ? 'BOTH'
            : (hasRide ? 'RIDE' : 'SEARCH');
        final String preservedAddress = (item.address.length > existing.address.length &&
                normalize(item.address).contains(normalize(existing.locationName)))
            ? item.address
            : existing.address;

        deduped[existingIdx] = LocationHistoryItem(
          id: existing.id ?? item.id,
          type: existing.type,
          locationName: existing.locationName,
          address: preservedAddress,
          latitude: existing.latitude,
          longitude: existing.longitude,
          source: mergedSource,
          fromPreviousRide: hasRide,
          lastUsedAt: existing.lastUsedAt ?? item.lastUsedAt,
        );
      } else {
        if (deduped.length < maxItems) {
          deduped.add(item);
        }
      }
    }
    return deduped;
  }

  static bool isSameLocation(LocationHistoryItem a, LocationHistoryItem b) {
    final addrA = normalize(a.address);
    final addrB = normalize(b.address);
    if (addrA.isNotEmpty && addrA == addrB) return true;
    if (isValidLocation(a.address, a.latitude, a.longitude) &&
        isValidLocation(b.address, b.latitude, b.longitude)) {
      return distanceMeters(a.latitude, a.longitude, b.latitude, b.longitude) <=
          dedupeDistanceMeters;
    }
    return false;
  }

  static double distanceMeters(double lat1, double lon1, double lat2, double lon2) {
    const double r = 6371000.0;
    const double p = pi / 180.0;
    final double dLat = (lat2 - lat1) * p;
    final double dLon = (lon2 - lon1) * p;
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * p) * cos(lat2 * p) * sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  /// Save a newly searched or selected pickup/drop location for the authenticated customer.
  Future<LocationHistoryItem?> saveLocation({
    required LocationHistoryType type,
    String? locationName,
    required String address,
    required double latitude,
    required double longitude,
  }) async {
    if (!isValidLocation(address, latitude, longitude)) {
      return null;
    }

    try {
      final token = await _authService.getToken();
      if (token == null || token.isEmpty) {
        return null;
      }

      final trimmedAddress = address.trim();
      final resolvedName = deriveLocationName(trimmedAddress, explicitName: locationName);

      final url = Uri.parse('${ApiConfig.baseUrl}/customer/location-history');
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'type': type.apiValue,
              'locationName': resolvedName,
              'address': trimmedAddress,
              'latitude': latitude,
              'longitude': longitude,
            }),
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> decoded = jsonDecode(response.body);
        return LocationHistoryItem.fromJson(decoded);
      }
    } catch (e) {
      debugPrint('LocationHistoryService saveLocation error ($type): $e');
    }
    return null;
  }
}
