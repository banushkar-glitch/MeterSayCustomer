import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/rides/activeride.dart';
import 'package:metersay_app/rides/locatingdriver.dart';
import 'package:metersay_app/rides/mapscreen.dart';
import 'package:metersay_app/rides/ridecompleted.dart';
import 'package:metersay_app/rides/rideraccepted.dart';
import 'package:metersay_app/services/active_ride_manager.dart';
import 'package:metersay_app/services/auth_service.dart';
import 'package:metersay_app/services/ride_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthService extends AuthService {
  bool loggedIn;
  _FakeAuthService({this.loggedIn = true});

  @override
  Future<bool> isLoggedIn() async => loggedIn;
}

class _FakeRideService extends RideService {
  Map<String, dynamic> activeResponse;
  Map<String, dynamic> detailsResponse;

  _FakeRideService({
    required this.activeResponse,
    this.detailsResponse = const {'success': false},
  });

  @override
  Future<Map<String, dynamic>> getActiveRide() async => activeResponse;

  @override
  Future<Map<String, dynamic>> getRideDetails(int rideId) async => detailsResponse;
}

Widget _wrapWithApp(Widget home, {GlobalKey<NavigatorState>? navigatorKey}) {
  return MaterialApp(
    navigatorKey: navigatorKey,
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('com.metersay.customer/active_ride');
  final List<MethodCall> platformCalls = [];

  setUp(() {
    platformCalls.clear();
    SharedPreferences.setMockInitialValues({'user_id': 101});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      platformCalls.add(call);
      if (call.method == 'moveToBackground') return true;
      if (call.method == 'requestNotificationPermission') return true;
      if (call.method == 'consumeNotificationLaunch') {
        return {'fromNotification': false, 'rideId': null};
      }
      return true;
    });
  });

  tearDown(() async {
    await ActiveRideManager.instance.clearActiveRide();
    ActiveRideManager.instance.disposeObserver();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('ActiveRideManager status & notification mapping', () {
    test('maps exact backend RideStatus enums to stages', () {
      expect(
        ActiveRideManager.mapStatusToStage('SEARCHING_DRIVER'),
        ActiveRideStage.searching,
      );
      expect(
        ActiveRideManager.mapStatusToStage('DRIVER_ASSIGNED'),
        ActiveRideStage.accepted,
      );
      expect(
        ActiveRideManager.mapStatusToStage('DRIVER_ARRIVING'),
        ActiveRideStage.accepted,
      );
      expect(
        ActiveRideManager.mapStatusToStage('DRIVER_ARRIVED'),
        ActiveRideStage.accepted,
      );
      expect(
        ActiveRideManager.mapStatusToStage('RIDE_STARTED'),
        ActiveRideStage.started,
      );
      expect(
        ActiveRideManager.mapStatusToStage('RIDE_COMPLETED'),
        ActiveRideStage.completed,
      );
      expect(
        ActiveRideManager.mapStatusToStage('CANCELLED'),
        ActiveRideStage.cancelled,
      );

      final searchingScreen = ActiveRideManager.buildScreenForRideData(
        {
          'rideId': 11,
          'status': 'SEARCHING_DRIVER',
          'pickupAddress': 'Kothrud, Pune',
          'dropAddress': 'Swargate, Pune',
        },
        ActiveRideStage.searching,
      );
      expect(searchingScreen, isA<LocatingDriverScreen>());
    });

    test('builds distinct ongoing notification content per status', () {
      final assigned = ActiveRideManager.buildNotificationPayload(
        rideId: 55,
        rawStatus: 'DRIVER_ASSIGNED',
      );
      expect(assigned.title, 'MeterSay');
      expect(assigned.statusLabel, 'Driver approaching');

      final arrived = ActiveRideManager.buildNotificationPayload(
        rideId: 55,
        rawStatus: 'DRIVER_ARRIVED',
        otp: '4821',
      );
      expect(arrived.body, contains('4821'));
      expect(arrived.statusLabel, 'Driver arrived');

      final started = ActiveRideManager.buildNotificationPayload(
        rideId: 55,
        rawStatus: 'RIDE_STARTED',
      );
      expect(started.statusLabel, 'Ride in progress');
    });
  });

  group('ActiveRideManager persistence & restoration', () {
    test('clears saved ride reference when logged in user changes', () async {
      await ActiveRideManager.instance.saveActiveRideId(88);
      expect(await ActiveRideManager.instance.getSavedActiveRideId(), 88);

      // Simulate another customer logging in with different user_id
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_id', 202);

      expect(await ActiveRideManager.instance.getSavedActiveRideId(), isNull);
    });

    test('resolveScreenAfterAuth restores RiderAccepted for DRIVER_ARRIVED with OTP', () async {
      ActiveRideManager.instance.configureForTesting(
        authService: _FakeAuthService(loggedIn: true),
        rideService: _FakeRideService(
          activeResponse: {
            'success': true,
            'hasActiveRide': true,
            'data': {
              'rideId': 77,
              'status': 'DRIVER_ARRIVED',
              'otp': '1234',
              'driverId': 5,
              'driverName': 'Mahesh Jagtap',
              'pickupAddress': 'Kothrud, Pune',
              'pickupLatitude': 18.5074,
              'pickupLongitude': 73.8077,
              'dropAddress': 'Swargate, Pune',
              'dropLatitude': 18.5018,
              'dropLongitude': 73.8636,
            },
          },
        ),
      );

      final screen = await ActiveRideManager.instance.resolveScreenAfterAuth();
      expect(screen, isA<RiderAccepted>());
      final accepted = screen as RiderAccepted;
      expect(accepted.rideId, 77);
      expect(accepted.otp, '1234');
      expect(await ActiveRideManager.instance.getSavedActiveRideId(), 77);
    });

    test('resolveScreenAfterAuth restores RideCompletedScreen if ride completed while offline/away', () async {
      await ActiveRideManager.instance.saveActiveRideId(91);

      ActiveRideManager.instance.configureForTesting(
        authService: _FakeAuthService(loggedIn: true),
        rideService: _FakeRideService(
          activeResponse: {'success': true, 'hasActiveRide': false, 'data': null},
          detailsResponse: {
            'success': true,
            'data': {
              'rideId': 91,
              'status': 'RIDE_COMPLETED',
              'driverId': 5,
              'driverName': 'Mahesh Jagtap',
              'pickupAddress': 'Kothrud, Pune',
              'dropAddress': 'Swargate, Pune',
            },
          },
        ),
      );

      final screen = await ActiveRideManager.instance.resolveScreenAfterAuth();
      expect(screen, isA<RideCompletedScreen>());
      expect(await ActiveRideManager.instance.getSavedActiveRideId(), isNull);
    });

    test('preserves saved ride ID when backend/network is unavailable', () async {
      await ActiveRideManager.instance.saveActiveRideId(99);

      ActiveRideManager.instance.configureForTesting(
        authService: _FakeAuthService(loggedIn: true),
        rideService: _FakeRideService(
          activeResponse: {'success': false, 'message': 'Network error'},
        ),
      );

      final screen = await ActiveRideManager.instance.resolveScreenAfterAuth();
      expect(screen, isNull);
      expect(await ActiveRideManager.instance.getSavedActiveRideId(), 99);
    });

    testWidgets('restoreActiveRideIfNeeded avoids duplicate screen push when already on matching stage', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final navKey = GlobalKey<NavigatorState>();
      final fakeRide = _FakeRideService(
        activeResponse: {
          'success': true,
          'hasActiveRide': true,
          'data': {
            'rideId': 123,
            'status': 'RIDE_STARTED',
            'driverName': 'Ramesh Shinde',
            'pickupAddress': 'Baner, Pune',
            'dropAddress': 'Hinjewadi, Pune',
          },
        },
      );

      ActiveRideManager.instance.configureForTesting(
        authService: _FakeAuthService(loggedIn: true),
        rideService: fakeRide,
        navigatorKey: navKey,
      );

      await tester.pumpWidget(
        _wrapWithApp(const Scaffold(body: Text('Root')), navigatorKey: navKey),
      );
      await tester.pump();

      final restoredFirst =
          await ActiveRideManager.instance.restoreActiveRideIfNeeded(trigger: 'test1');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(restoredFirst, isTrue);
      expect(find.byType(ActiveRideScreen), findsOneWidget);

      // Register current active screen as ActiveRideScreen initState would on real build
      ActiveRideManager.instance.registerActiveScreen(
        stage: ActiveRideStage.started,
        rideId: 123,
        initialStatus: 'RIDE_STARTED',
      );

      // Second restoration attempt should keep the existing screen without error/duplication
      final restoredSecond =
          await ActiveRideManager.instance.restoreActiveRideIfNeeded(trigger: 'test2');
      await tester.pump();
      expect(restoredSecond, isTrue);
      expect(find.byType(ActiveRideScreen), findsOneWidget);
    });

    testWidgets('Android Back button on RiderAccepted invokes minimize rather than popping', (tester) async {
      ActiveRideManager.instance.configureForTesting(
        authService: _FakeAuthService(loggedIn: true),
        rideService: _FakeRideService(
          activeResponse: {'success': false},
        ),
      );

      await tester.pumpWidget(
        _wrapWithApp(
          const RiderAccepted(
            rideId: 501,
            driverName: 'Mahesh Jagtap',
            autoNumber: 'MH 12 AA 1234',
            pickupAddress: 'Kothrud, Pune',
          ),
        ),
      );
      await tester.pump();

      // Simulate system Back button
      final dynamic widgetsAppState = tester.state(find.byType(WidgetsApp));
      await widgetsAppState.didPopRoute();
      await tester.pump();

      // Screen remains mounted and did not pop, and moveToBackground was called
      expect(find.byType(RiderAccepted), findsOneWidget);
      expect(
        platformCalls.any((call) => call.method == 'moveToBackground'),
        isTrue,
      );
    });

    testWidgets('restoreActiveRideIfNeeded navigates to MappingScreen when cancelled in background', (tester) async {
      final navKey = GlobalKey<NavigatorState>();
      await ActiveRideManager.instance.saveActiveRideId(700);
      ActiveRideManager.instance.registerActiveScreen(
        stage: ActiveRideStage.accepted,
        rideId: 700,
      );

      ActiveRideManager.instance.configureForTesting(
        authService: _FakeAuthService(loggedIn: true),
        rideService: _FakeRideService(
          activeResponse: {'success': true, 'hasActiveRide': false, 'data': null},
          detailsResponse: {
            'success': true,
            'data': {'rideId': 700, 'status': 'CANCELLED'},
          },
        ),
        navigatorKey: navKey,
      );

      await tester.pumpWidget(
        _wrapWithApp(const Scaffold(body: Text('Active')), navigatorKey: navKey),
      );
      await tester.pump();

      await ActiveRideManager.instance.restoreActiveRideIfNeeded(trigger: 'cancel_check');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(MappingScreen), findsOneWidget);
      expect(await ActiveRideManager.instance.getSavedActiveRideId(), isNull);
    });
  });
}
