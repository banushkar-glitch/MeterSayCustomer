import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/rides/bookride.dart';
import 'package:metersay_app/rides/pickupdroplocation.dart';
import 'package:metersay_app/services/location_history_service.dart';

class _FakeLocationHistoryService extends LocationHistoryService {
  final Future<CombinedLocationHistoryResult> Function(LocationHistoryType)?
      onGetCombinedHistory;
  final List<Map<String, dynamic>> savedCalls = [];
  int getCalls = 0;

  _FakeLocationHistoryService({this.onGetCombinedHistory});

  @override
  Future<CombinedLocationHistoryResult> getCombinedHistory(
    LocationHistoryType type,
  ) async {
    getCalls++;
    if (onGetCombinedHistory != null) {
      return onGetCombinedHistory!(type);
    }
    return const CombinedLocationHistoryResult(items: []);
  }

  @override
  Future<LocationHistoryItem?> saveLocation({
    required LocationHistoryType type,
    String? locationName,
    required String address,
    required double latitude,
    required double longitude,
  }) async {
    savedCalls.add({
      'type': type,
      'locationName': locationName,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    });
    return LocationHistoryItem(
      type: type,
      locationName: locationName ?? address,
      address: address,
      latitude: latitude,
      longitude: longitude,
      lastUsedAt: DateTime.now(),
    );
  }
}

Widget _buildTestApp(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: child,
  );
}

void main() {
  group('LocationHistoryService combined search + completed rides', () {
    test('extractFromRides includes only RIDE_COMPLETED rides ordered by completedAt', () {
      final rides = [
        {
          'status': 'CANCELLED',
          'pickupAddress': 'Cancelled Pickup, Pune',
          'pickupLatitude': 18.5500,
          'pickupLongitude': 73.8500,
          'dropAddress': 'Cancelled Drop, Pune',
          'dropLatitude': 18.5600,
          'dropLongitude': 73.8600,
          'createdAt': '2026-12-14T13:00:00',
        },
        {
          'status': 'SEARCHING_DRIVER',
          'pickupAddress': 'Active Pickup, Pune',
          'pickupLatitude': 18.5400,
          'pickupLongitude': 73.8400,
          'dropAddress': 'Active Drop, Pune',
          'dropLatitude': 18.5700,
          'dropLongitude': 73.8700,
          'createdAt': '2026-12-14T12:30:00',
        },
        {
          'status': 'RIDE_COMPLETED',
          'pickupAddress': 'Kothrud Depot, Pune, Maharashtra',
          'pickupLatitude': 18.5074,
          'pickupLongitude': 73.8077,
          'dropAddress': 'Hinjewadi Phase 1, Pune, Maharashtra',
          'dropLatitude': 18.5913,
          'dropLongitude': 73.7389,
          'createdAt': '2026-12-14T09:30:00',
          'completedAt': '2026-12-14T12:00:00',
        },
        {
          'status': 'RIDE_COMPLETED',
          'pickupAddress': 'Swargate, Pune, Maharashtra',
          'pickupLatitude': 18.5018,
          'pickupLongitude': 73.8636,
          'dropAddress': 'Pune Station, Pune, Maharashtra',
          'dropLatitude': 18.5289,
          'dropLongitude': 73.8744,
          'createdAt': '2026-12-14T10:30:00',
          'completedAt': '2026-12-14T11:00:00',
        },
      ];

      final pickups = LocationHistoryService.extractFromRides(
        rides,
        LocationHistoryType.pickup,
      );
      expect(pickups.length, 2);
      expect(pickups[0].address, 'Kothrud Depot, Pune, Maharashtra');
      expect(pickups[1].address, 'Swargate, Pune, Maharashtra');

      final drops = LocationHistoryService.extractFromRides(
        rides,
        LocationHistoryType.drop,
      );
      expect(drops.length, 2);
      expect(drops[0].address, 'Hinjewadi Phase 1, Pune, Maharashtra');
      expect(drops[1].address, 'Pune Station, Pune, Maharashtra');
    });

    test('combineAndDeduplicate merges search and completed rides via address & proximity keeping latest usage date', () {
      final tOldSearch = DateTime(2026, 12, 14, 9, 0);
      final tRide = DateTime(2026, 12, 14, 11, 0);
      final tNewSearch = DateTime(2026, 12, 14, 12, 0);

      final searchItems = [
        LocationHistoryItem(
          type: LocationHistoryType.pickup,
          locationName: 'Swargate, Pune',
          address: 'Swargate Bus Stand, Pune, Maharashtra',
          latitude: 18.5018,
          longitude: 73.8636,
          source: 'SEARCH',
          fromPreviousRide: false,
          lastUsedAt: tNewSearch,
        ),
        // Older search within ~15m of completed ride pickup with shorter address
        LocationHistoryItem(
          type: LocationHistoryType.pickup,
          locationName: 'Kothrud, Pune',
          address: 'Kothrud, Pune',
          latitude: 18.50745,
          longitude: 73.80775,
          source: 'SEARCH',
          fromPreviousRide: false,
          lastUsedAt: tOldSearch,
        ),
      ];

      final rideItems = [
        LocationHistoryItem(
          type: LocationHistoryType.pickup,
          locationName: 'Kothrud Depot, Paud Road',
          address: 'Kothrud Depot, Paud Road, Pune, Maharashtra',
          latitude: 18.5074,
          longitude: 73.8077,
          source: 'RIDE',
          fromPreviousRide: true,
          lastUsedAt: tRide,
        ),
      ];

      final combined = LocationHistoryService.combineAndDeduplicate(
        searchItems,
        rideItems,
      );

      expect(combined.length, 2);
      expect(combined[0].address, 'Swargate Bus Stand, Pune, Maharashtra');
      expect(combined[0].lastUsedAt, tNewSearch);

      // Proximity-matched duplicate appears once, uses latest usage date (tRide),
      // and preserves the fuller complete address
      expect(combined[1].address, 'Kothrud Depot, Paud Road, Pune, Maharashtra');
      expect(combined[1].lastUsedAt, tRide);
      expect(combined[1].fromPreviousRide, isTrue);
      expect(combined[1].source, 'BOTH');
    });
  });

  group('PickupDropLocation loading, error/retry, empty state, and independent selection', () {
    testWidgets('shows loading indicator while retrieving both sources then combined results', (tester) async {
      final completer = Completer<CombinedLocationHistoryResult>();
      final fakeService = _FakeLocationHistoryService(
        onGetCombinedHistory: (type) {
          if (type == LocationHistoryType.pickup) return completer.future;
          return Future.value(const CombinedLocationHistoryResult(items: []));
        },
      );

      await tester.pumpWidget(
        _buildTestApp(
          PickupDropLocation(historyService: fakeService),
        ),
      );
      await tester.pump();

      // Loading indicator visible while awaiting both sources
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(
        CombinedLocationHistoryResult(
          items: [
            LocationHistoryItem(
              type: LocationHistoryType.pickup,
              locationName: 'FC Road',
              address: 'FC Road, Shivajinagar, Pune',
              latitude: 18.5236,
              longitude: 73.8415,
              source: 'BOTH',
              fromPreviousRide: true,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('FC Road'), findsOneWidget);
      expect(find.text('FC Road, Shivajinagar, Pune'), findsOneWidget);
    });

    testWidgets('handles one failing source without hiding data from the other and provides retry', (tester) async {
      bool shouldFailSearch = true;
      final fakeService = _FakeLocationHistoryService(
        onGetCombinedHistory: (type) async {
          if (type == LocationHistoryType.pickup) {
            return CombinedLocationHistoryResult(
              items: [
                LocationHistoryItem(
                  type: LocationHistoryType.pickup,
                  locationName: 'Ride Pickup',
                  address: 'Ride Pickup, Baner, Pune',
                  latitude: 18.5590,
                  longitude: 73.7868,
                  source: 'RIDE',
                  fromPreviousRide: true,
                ),
              ],
              searchFailed: shouldFailSearch,
              ridesFailed: false,
            );
          }
          return const CombinedLocationHistoryResult(
            items: [],
            searchFailed: true,
            ridesFailed: true,
          );
        },
      );

      await tester.pumpWidget(
        _buildTestApp(
          PickupDropLocation(historyService: fakeService),
        ),
      );
      await tester.pumpAndSettle();

      // Pickup shows surviving completed ride record + partial-error Retry banner
      expect(find.text('Ride Pickup'), findsOneWidget);
      expect(find.text('Some history could not be loaded'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      // Switching to Drop when both sources failed does NOT show empty state
      await tester.tap(find.widgetWithText(TextField, 'Drop location'));
      await tester.pumpAndSettle();
      expect(find.text('No recent drop locations'), findsNothing);
      expect(find.text('Unable to load recent locations'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      // Retrying succeeds and clears error banner
      shouldFailSearch = false;
      final initialCalls = fakeService.getCalls;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(fakeService.getCalls, greaterThan(initialCalls));
    });

    testWidgets('shows empty state only when both sources succeed with zero records', (tester) async {
      final fakeService = _FakeLocationHistoryService(
        onGetCombinedHistory: (_) async => const CombinedLocationHistoryResult(
          items: [],
          searchFailed: false,
          ridesFailed: false,
        ),
      );

      await tester.pumpWidget(
        _buildTestApp(
          PickupDropLocation(historyService: fakeService),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No recent pickup locations'), findsOneWidget);
      expect(find.text('Unable to load recent locations'), findsNothing);
    });

    testWidgets('supports selecting drop and pickup independently and updates coordinates', (tester) async {
      final fakeService = _FakeLocationHistoryService(
        onGetCombinedHistory: (type) async {
          if (type == LocationHistoryType.pickup) {
            return CombinedLocationHistoryResult(
              items: [
                LocationHistoryItem(
                  type: LocationHistoryType.pickup,
                  locationName: 'Pickup Alpha',
                  address: 'Pickup Alpha, Kothrud, Pune',
                  latitude: 18.5074,
                  longitude: 73.8077,
                  source: 'SEARCH',
                  fromPreviousRide: false,
                ),
              ],
            );
          }
          return CombinedLocationHistoryResult(
            items: [
              LocationHistoryItem(
                type: LocationHistoryType.drop,
                locationName: 'Drop Beta',
                address: 'Drop Beta, Hinjewadi, Pune',
                latitude: 18.5913,
                longitude: 73.7389,
                source: 'RIDE',
                fromPreviousRide: true,
              ),
            ],
          );
        },
      );

      // Opened without initial pickup so drop and pickup can be selected independently
      await tester.pumpWidget(
        _buildTestApp(
          PickupDropLocation(historyService: fakeService),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Drop field first and select a Drop history item
      await tester.tap(find.widgetWithText(TextField, 'Drop location'));
      await tester.pumpAndSettle();
      expect(find.text('Drop Beta'), findsOneWidget);

      await tester.tap(find.text('Drop Beta'));
      await tester.pumpAndSettle();

      // Drop field is populated, stays on screen because Pickup isn't set yet, and switches to Pickup
      expect(find.widgetWithText(TextField, 'Drop Beta'), findsOneWidget);
      expect(find.byType(BookRideScreen), findsNothing);
      expect(find.text('Pickup Alpha'), findsOneWidget);

      // Select Pickup -> populates pickup field and switches back to Drop
      await tester.tap(find.text('Pickup Alpha'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Pickup Alpha'), findsOneWidget);

      // Tap Drop item now that both pickup & drop are set -> navigates to BookRideScreen
      await tester.tap(find.text('Drop Beta').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(BookRideScreen), findsOneWidget);
      final bookRideWidget = tester.widget<BookRideScreen>(find.byType(BookRideScreen));
      expect(bookRideWidget.pickupLatitude, 18.5074);
      expect(bookRideWidget.pickupLongitude, 73.8077);
      expect(bookRideWidget.destinationLatitude, 18.5913);
      expect(bookRideWidget.destinationLongitude, 73.7389);
    });
  });
}
