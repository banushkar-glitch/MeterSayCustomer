import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:metersay_app/rides/activeride.dart';
import 'package:metersay_app/rides/locatingdriver.dart';
import 'package:metersay_app/rides/mapscreen.dart';
import 'package:metersay_app/rides/ridecompleted.dart';
import 'package:metersay_app/rides/rideraccepted.dart';
import 'auth_service.dart';
import 'ride_service.dart';

enum ActiveRideStage {
  searching,
  accepted,
  started,
  completed,
  cancelled,
  unknown,
}

class ActiveRideNotificationPayload {
  final String title;
  final String body;
  final String statusLabel;

  const ActiveRideNotificationPayload({
    required this.title,
    required this.body,
    required this.statusLabel,
  });
}

class ActiveRideManager with WidgetsBindingObserver {
  ActiveRideManager._internal();

  static final ActiveRideManager instance = ActiveRideManager._internal();

  static const MethodChannel _channel =
      MethodChannel('com.metersay.customer/active_ride');

  static const String _keyActiveRideId = 'active_ride_id';
  static const String _keyActiveRideUserId = 'active_ride_user_id';

  GlobalKey<NavigatorState>? _navigatorKey;
  RideService _rideService = RideService();
  AuthService _authService = AuthService();

  bool _initialized = false;
  bool _isRestoring = false;
  bool _permissionRequestedThisSession = false;

  int? _activeRideId;
  String? _activeStatus;
  String? _activeOtp;
  String? _lastNotificationKey;

  ActiveRideStage? _currentRouteStage;
  int? _currentRouteRideId;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  int? get activeRideId => _activeRideId;
  ActiveRideStage? get currentRouteStage => _currentRouteStage;

  @visibleForTesting
  void configureForTesting({
    RideService? rideService,
    AuthService? authService,
    GlobalKey<NavigatorState>? navigatorKey,
  }) {
    if (rideService != null) _rideService = rideService;
    if (authService != null) _authService = authService;
    if (navigatorKey != null) _navigatorKey = navigatorKey;
  }

  void initialize(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addObserver(this);

    if (_isAndroid) {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'onNotificationTapped') {
          final args = call.arguments;
          int? rideId;
          if (args is Map && args['rideId'] is int) {
            rideId = args['rideId'] as int;
          }
          await handleNotificationTap(rideId: rideId);
        }
      });
    }
  }

  void disposeObserver() {
    if (!_initialized) return;
    WidgetsBinding.instance.removeObserver(this);
    _initialized = false;
  }

  /// Map raw backend RideStatus string to normalized stage.
  static ActiveRideStage mapStatusToStage(String? rawStatus) {
    final normalized = (rawStatus ?? '').trim().toUpperCase();
    switch (normalized) {
      case 'SEARCHING_DRIVER':
        return ActiveRideStage.searching;
      case 'DRIVER_ASSIGNED':
      case 'DRIVER_ARRIVING':
      case 'DRIVER_ARRIVED':
      case 'DRIVER_ACCEPTED':
      case 'ACCEPTED':
      case 'ARRIVED':
        return ActiveRideStage.accepted;
      case 'RIDE_STARTED':
      case 'STARTED':
      case 'IN_PROGRESS':
        return ActiveRideStage.started;
      case 'RIDE_COMPLETED':
      case 'COMPLETED':
      case 'FINISHED':
      case 'ENDED':
      case 'DROPPED':
        return ActiveRideStage.completed;
      case 'CANCELLED':
        return ActiveRideStage.cancelled;
      default:
        return ActiveRideStage.unknown;
    }
  }

  static bool isStageActive(ActiveRideStage stage) {
    return stage == ActiveRideStage.searching ||
        stage == ActiveRideStage.accepted ||
        stage == ActiveRideStage.started;
  }

  static ActiveRideNotificationPayload buildNotificationPayload({
    required int rideId,
    required String? rawStatus,
    String? otp,
  }) {
    final normalized = (rawStatus ?? '').trim().toUpperCase();
    switch (normalized) {
      case 'SEARCHING_DRIVER':
        return const ActiveRideNotificationPayload(
          title: 'MeterSay',
          body: 'Your ride is active. Searching for nearby drivers.',
          statusLabel: 'Locating driver',
        );
      case 'DRIVER_ARRIVED':
      case 'ARRIVED':
        final cleanOtp = otp?.trim();
        final body = (cleanOtp != null && cleanOtp.isNotEmpty)
            ? 'Your driver has arrived. Share OTP $cleanOtp.'
            : 'Your driver has arrived at pickup.';
        return ActiveRideNotificationPayload(
          title: 'MeterSay',
          body: body,
          statusLabel: 'Driver arrived',
        );
      case 'DRIVER_ARRIVING':
        return const ActiveRideNotificationPayload(
          title: 'MeterSay',
          body: 'Your ride is active. Your driver is arriving soon.',
          statusLabel: 'Driver approaching',
        );
      case 'DRIVER_ASSIGNED':
      case 'DRIVER_ACCEPTED':
      case 'ACCEPTED':
        return const ActiveRideNotificationPayload(
          title: 'MeterSay',
          body: 'Your ride is active. Your driver is on the way.',
          statusLabel: 'Driver approaching',
        );
      case 'RIDE_STARTED':
      case 'STARTED':
      case 'IN_PROGRESS':
        return const ActiveRideNotificationPayload(
          title: 'MeterSay',
          body: 'Your ride is active. Trip in progress.',
          statusLabel: 'Ride in progress',
        );
      default:
        return const ActiveRideNotificationPayload(
          title: 'MeterSay',
          body: 'Your ride is active.',
          statusLabel: 'Active ride',
        );
    }
  }

  static int? parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  /// Build the exact existing screen widget corresponding to a backend ride payload.
  static Widget? buildScreenForRideData(
    Map<String, dynamic> data,
    ActiveRideStage stage,
  ) {
    final int? rideId = parseInt(data['rideId'] ?? data['id'] ?? data['bookingId']);
    final int? driverId = parseInt(
      data['driverId'] ?? data['driver']?['id'] ?? data['driver']?['driverId'],
    );
    final String? pickupAddress = data['pickupAddress']?.toString();
    final double? pickupLat = (data['pickupLatitude'] as num?)?.toDouble();
    final double? pickupLng = (data['pickupLongitude'] as num?)?.toDouble();
    final String? dropAddress = data['dropAddress']?.toString();
    final double? dropLat = (data['dropLatitude'] as num?)?.toDouble();
    final double? dropLng = (data['dropLongitude'] as num?)?.toDouble();
    final double? driverLat = (data['driverLatitude'] as num?)?.toDouble();
    final double? driverLng = (data['driverLongitude'] as num?)?.toDouble();
    final String? driverName = data['driverName']?.toString();
    final String? driverPhone = data['driverPhoneNumber']?.toString();
    final String? driverPhoto =
        (data['driverPhotoUrl'] ?? data['driverPhoto'])?.toString();
    final String? autoNumber = data['autoNumber']?.toString();
    final String? autoModel = data['autoModel']?.toString();
    final double? searchRadius =
        (data['searchRadiusMeters'] as num?)?.toDouble();
    final String rawStatus = (data['status'] ?? '').toString().toUpperCase().trim();

    switch (stage) {
      case ActiveRideStage.searching:
        return LocatingDriverScreen(
          rideId: rideId,
          pickupAddress: pickupAddress,
          pickupLatitude: pickupLat,
          pickupLongitude: pickupLng,
          dropAddress: dropAddress,
          dropLatitude: dropLat,
          dropLongitude: dropLng,
          initialSearchRadius: searchRadius,
        );
      case ActiveRideStage.accepted:
        final bool arrived = rawStatus == 'DRIVER_ARRIVED' || rawStatus == 'ARRIVED';
        return RiderAccepted(
          rideId: rideId,
          driverId: driverId,
          driverName: driverName,
          driverPhoneNumber: driverPhone,
          driverPhotoUrl: driverPhoto,
          autoNumber: autoNumber,
          autoModel: autoModel,
          driverLatitude: driverLat,
          driverLongitude: driverLng,
          pickupAddress: pickupAddress,
          pickupLatitude: pickupLat,
          pickupLongitude: pickupLng,
          dropAddress: dropAddress,
          dropLatitude: dropLat,
          dropLongitude: dropLng,
          otp: arrived ? data['otp']?.toString() : null,
        );
      case ActiveRideStage.started:
        return ActiveRideScreen(
          rideId: rideId,
          driverId: driverId,
          driverName: driverName,
          driverPhoneNumber: driverPhone,
          driverPhotoUrl: driverPhoto,
          autoNumber: autoNumber,
          autoModel: autoModel,
          driverLatitude: driverLat,
          driverLongitude: driverLng,
          pickupAddress: pickupAddress,
          pickupLatitude: pickupLat,
          pickupLongitude: pickupLng,
          dropAddress: dropAddress,
          dropLatitude: dropLat,
          dropLongitude: dropLng,
        );
      case ActiveRideStage.completed:
        return RideCompletedScreen(
          rideId: rideId,
          driverId: driverId,
          driverName: driverName,
          autoNumber: autoNumber,
          pickupAddress: pickupAddress,
          dropAddress: dropAddress,
          pickupLatitude: pickupLat,
          pickupLongitude: pickupLng,
          dropLatitude: dropLat,
          dropLongitude: dropLng,
        );
      case ActiveRideStage.cancelled:
      case ActiveRideStage.unknown:
        return null;
    }
  }

  /// Register which ride screen is currently mounted so restoration avoids duplicates.
  void registerActiveScreen({
    required ActiveRideStage stage,
    int? rideId,
    String? initialStatus,
    String? otp,
  }) {
    _currentRouteStage = stage;
    if (rideId != null) {
      _currentRouteRideId = rideId;
      onRideStatusSync(
        rideId: rideId,
        rawStatus: initialStatus ?? _defaultStatusForStage(stage),
        otp: otp,
      );
    }
  }

  void unregisterActiveScreen(ActiveRideStage stage, int? rideId) {
    if (_currentRouteStage == stage &&
        (_currentRouteRideId == null || rideId == null || _currentRouteRideId == rideId)) {
      _currentRouteStage = null;
      _currentRouteRideId = null;
    }
  }

  String _defaultStatusForStage(ActiveRideStage stage) {
    switch (stage) {
      case ActiveRideStage.searching:
        return 'SEARCHING_DRIVER';
      case ActiveRideStage.accepted:
        return 'DRIVER_ASSIGNED';
      case ActiveRideStage.started:
        return 'RIDE_STARTED';
      case ActiveRideStage.completed:
        return 'RIDE_COMPLETED';
      case ActiveRideStage.cancelled:
        return 'CANCELLED';
      case ActiveRideStage.unknown:
        return '';
    }
  }

  Future<void> onRideDataUpdated(Map<String, dynamic> data) async {
    final int? rideId = parseInt(data['rideId'] ?? data['id'] ?? data['bookingId']);
    final String rawStatus =
        (data['status'] ?? data['rideStatus'] ?? '').toString().trim();
    final String? otp = data['otp']?.toString();
    await onRideStatusSync(
      rideId: rideId ?? _activeRideId,
      rawStatus: rawStatus,
      otp: otp,
    );
  }

  Future<void> onRideStatusSync({
    required int? rideId,
    required String rawStatus,
    String? otp,
  }) async {
    final stage = mapStatusToStage(rawStatus);
    if (stage == ActiveRideStage.completed || stage == ActiveRideStage.cancelled) {
      await clearActiveRide();
      return;
    }
    if (!isStageActive(stage) || rideId == null) {
      return;
    }

    _activeRideId = rideId;
    _activeStatus = rawStatus.trim().toUpperCase();
    if (otp != null && otp.trim().isNotEmpty) {
      _activeOtp = otp.trim();
    }

    await saveActiveRideId(rideId);
    await _ensureNotificationPermission();
    await _syncNotification(force: false);
  }

  Future<void> saveActiveRideId(int rideId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyActiveRideId, rideId);
      final int? userId = prefs.getInt('user_id');
      if (userId != null) {
        await prefs.setInt(_keyActiveRideUserId, userId);
      }
    } catch (e) {
      debugPrint('ActiveRideManager saveActiveRideId error: $e');
    }
  }

  Future<int?> getSavedActiveRideId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? savedRideId = prefs.getInt(_keyActiveRideId);
      if (savedRideId == null) return null;

      final int? savedUserId = prefs.getInt(_keyActiveRideUserId);
      final int? currentUserId = prefs.getInt('user_id');
      if (savedUserId != null &&
          currentUserId != null &&
          savedUserId != currentUserId) {
        await clearActiveRide();
        return null;
      }
      return savedRideId;
    } catch (e) {
      debugPrint('ActiveRideManager getSavedActiveRideId error: $e');
      return null;
    }
  }

  Future<void> clearActiveRide() async {
    _activeRideId = null;
    _activeStatus = null;
    _activeOtp = null;
    _lastNotificationKey = null;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyActiveRideId);
      await prefs.remove(_keyActiveRideUserId);
    } catch (e) {
      debugPrint('ActiveRideManager clearActiveRide prefs error: $e');
    }

    await cancelNotification();
  }

  Future<void> _ensureNotificationPermission() async {
    if (!_isAndroid || _permissionRequestedThisSession) return;
    _permissionRequestedThisSession = true;
    try {
      await _channel.invokeMethod('requestNotificationPermission');
    } catch (e) {
      debugPrint('ActiveRideManager notification permission error: $e');
    }
  }

  Future<void> _syncNotification({required bool force}) async {
    if (!_isAndroid) return;
    final int? rideId = _activeRideId;
    final String? status = _activeStatus;
    if (rideId == null || status == null || status.isEmpty) return;

    final stage = mapStatusToStage(status);
    if (!isStageActive(stage)) return;

    final String? effectiveOtp =
        (status == 'DRIVER_ARRIVED' || status == 'ARRIVED') ? _activeOtp : null;
    final String key = '$rideId|$status|${effectiveOtp ?? ''}';
    if (!force && _lastNotificationKey == key) {
      return;
    }
    _lastNotificationKey = key;

    final payload = buildNotificationPayload(
      rideId: rideId,
      rawStatus: status,
      otp: effectiveOtp,
    );

    try {
      await _channel.invokeMethod('showOrUpdateRideNotification', {
        'rideId': rideId,
        'title': payload.title,
        'body': payload.body,
        'statusLabel': payload.statusLabel,
      });
    } catch (e) {
      debugPrint('ActiveRideManager showOrUpdateRideNotification error: $e');
    }
  }

  Future<void> cancelNotification() async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('cancelRideNotification');
    } catch (e) {
      debugPrint('ActiveRideManager cancelRideNotification error: $e');
    }
  }

  /// Minimize the Android task instead of popping the active ride screen.
  Future<void> minimizeApp() async {
    if (!_isAndroid) return;
    await _syncNotification(force: true);
    try {
      await _channel.invokeMethod('moveToBackground');
    } catch (e) {
      debugPrint('ActiveRideManager moveToBackground error: $e');
    }
  }

  Future<bool> wasLaunchedFromNotification() async {
    if (!_isAndroid) return false;
    try {
      final res = await _channel.invokeMethod('consumeNotificationLaunch');
      if (res is Map && res['fromNotification'] == true) {
        return true;
      }
    } catch (e) {
      debugPrint('ActiveRideManager consumeNotificationLaunch error: $e');
    }
    return false;
  }

  Future<void> handleNotificationTap({int? rideId}) async {
    if (rideId != null && _activeRideId == null) {
      _activeRideId = rideId;
    }
    await restoreActiveRideIfNeeded(trigger: 'notification_tap');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      if (_activeRideId != null && _activeStatus != null) {
        _syncNotification(force: true);
      }
    } else if (state == AppLifecycleState.resumed) {
      restoreActiveRideIfNeeded(trigger: 'lifecycle_resumed');
    }
  }

  /// Resolve initial destination widget after startup or login.
  /// Returns null when there is no active ride (or offline), so caller navigates to MappingScreen.
  Future<Widget?> resolveScreenAfterAuth() async {
    if (_isRestoring) return null;
    _isRestoring = true;
    try {
      final bool loggedIn = await _authService.isLoggedIn();
      if (!loggedIn) {
        await clearActiveRide();
        return null;
      }

      final int? savedRideId = await getSavedActiveRideId();
      final activeResp = await _rideService
          .getActiveRide()
          .timeout(const Duration(seconds: 5), onTimeout: () => {'success': false});

      if (activeResp['success'] == true &&
          activeResp['hasActiveRide'] == true &&
          activeResp['data'] is Map<String, dynamic>) {
        final data = activeResp['data'] as Map<String, dynamic>;
        final stage = mapStatusToStage(data['status']?.toString());
        if (isStageActive(stage)) {
          await onRideDataUpdated(data);
          return buildScreenForRideData(data, stage);
        }
      } else if (activeResp['success'] == true &&
          activeResp['hasActiveRide'] == false) {
        if (savedRideId != null) {
          final detailsResp = await _rideService
              .getRideDetails(savedRideId)
              .timeout(const Duration(seconds: 5), onTimeout: () => {'success': false});
          if (detailsResp['success'] == true &&
              detailsResp['data'] is Map<String, dynamic>) {
            final details = detailsResp['data'] as Map<String, dynamic>;
            final stage = mapStatusToStage(details['status']?.toString());
            await clearActiveRide();
            if (stage == ActiveRideStage.completed) {
              return buildScreenForRideData(details, stage);
            }
          } else if (detailsResp['success'] == true ||
              detailsResp['message'] == 'Failed to fetch ride details') {
            await clearActiveRide();
          }
        } else {
          await cancelNotification();
        }
      }
    } catch (e) {
      debugPrint('ActiveRideManager resolveScreenAfterAuth error: $e');
    } finally {
      _isRestoring = false;
    }
    return null;
  }

  /// Validate active ride with backend on app resume or notification tap,
  /// restoring or advancing to the exact existing screen without duplicates.
  Future<bool> restoreActiveRideIfNeeded({String trigger = 'unknown'}) async {
    if (_isRestoring) return false;
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) return false;

    _isRestoring = true;
    try {
      final bool loggedIn = await _authService.isLoggedIn();
      if (!loggedIn) {
        await clearActiveRide();
        return false;
      }

      final int? savedRideId = await getSavedActiveRideId();
      final activeResp = await _rideService.getActiveRide();

      if (activeResp['success'] == true &&
          activeResp['hasActiveRide'] == true &&
          activeResp['data'] is Map<String, dynamic>) {
        final data = activeResp['data'] as Map<String, dynamic>;
        final int? rideId = parseInt(data['rideId'] ?? data['id'] ?? data['bookingId']);
        final stage = mapStatusToStage(data['status']?.toString());
        if (!isStageActive(stage)) {
          return false;
        }

        await onRideDataUpdated(data);

        // If already displaying the matching stage & rideId, do not push a duplicate screen.
        if (_currentRouteStage == stage &&
            (_currentRouteRideId == null || _currentRouteRideId == rideId)) {
          return true;
        }

        final targetScreen = buildScreenForRideData(data, stage);
        if (targetScreen != null) {
          navigator.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => targetScreen),
            (route) => false,
          );
          return true;
        }
      } else if (activeResp['success'] == true &&
          activeResp['hasActiveRide'] == false) {
        if (savedRideId != null) {
          final detailsResp = await _rideService.getRideDetails(savedRideId);
          if (detailsResp['success'] == true &&
              detailsResp['data'] is Map<String, dynamic>) {
            final details = detailsResp['data'] as Map<String, dynamic>;
            final stage = mapStatusToStage(details['status']?.toString());
            await clearActiveRide();

            if (stage == ActiveRideStage.completed) {
              if (_currentRouteStage != ActiveRideStage.completed) {
                final completedScreen = buildScreenForRideData(details, stage);
                if (completedScreen != null) {
                  navigator.pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => completedScreen),
                    (route) => false,
                  );
                }
              }
              return true;
            } else if (stage == ActiveRideStage.cancelled &&
                _currentRouteStage != null &&
                isStageActive(_currentRouteStage!)) {
              _currentRouteStage = null;
              _currentRouteRideId = null;
              navigator.pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const MappingScreen()),
                (route) => false,
              );
            }
          } else if (detailsResp['message'] == 'Failed to fetch ride details') {
            await clearActiveRide();
          }
        } else if (_currentRouteStage != null && isStageActive(_currentRouteStage!)) {
          await clearActiveRide();
        }
      }
    } catch (e) {
      debugPrint('ActiveRideManager restore ($trigger) error: $e');
    } finally {
      _isRestoring = false;
    }
    return false;
  }
}
