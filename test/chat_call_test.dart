import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/rides/ride_chat_screen.dart';
import 'package:metersay_app/rides/rideraccepted.dart';
import 'package:metersay_app/services/active_ride_manager.dart';
import 'package:metersay_app/services/chat_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeChatService extends ChatService {
  List<ChatMessageModel> history;
  final List<String> sentMessages = [];

  _FakeChatService({required this.history});

  @override
  Future<String?> getToken() async => null; // Keep WebSocket disabled in unit test

  @override
  Future<List<ChatMessageModel>> fetchMessages(int rideId) async => history;

  @override
  Future<ChatMessageModel> sendMessageRest(int rideId, String content) async {
    sentMessages.add(content.trim());
    return ChatMessageModel(
      id: 99,
      rideId: rideId,
      senderId: 101,
      senderName: 'Customer',
      senderRole: 'CUSTOMER',
      content: content.trim(),
      status: 'SENT',
      createdAt: DateTime(2026, 4, 1, 10, 30),
    );
  }
}

Widget _wrapWithApp(Widget home) {
  return MaterialApp(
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

  const MethodChannel activeRideChannel =
      MethodChannel('com.metersay.customer/active_ride');
  const MethodChannel urlLauncherChannel =
      MethodChannel('plugins.flutter.io/url_launcher');

  final List<MethodCall> urlLauncherCalls = [];

  setUp(() {
    urlLauncherCalls.clear();
    SharedPreferences.setMockInitialValues({'user_id': 101});

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(activeRideChannel, (MethodCall call) async {
      if (call.method == 'consumeNotificationLaunch') {
        return {'fromNotification': false, 'rideId': null};
      }
      return true;
    });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(urlLauncherChannel, (MethodCall call) async {
      urlLauncherCalls.add(call);
      if (call.method == 'canLaunch') return true;
      if (call.method == 'launch' || call.method == 'launchUrl') return true;
      return true;
    });
  });

  tearDown(() async {
    await ActiveRideManager.instance.clearActiveRide();
    ActiveRideManager.instance.disposeObserver();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(activeRideChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(urlLauncherChannel, null);
  });

  group('ChatService & ChatMessageModel', () {
    test('buildWebSocketUri converts http/https to ws/wss with rideId and token', () {
      final wsUri = ChatService.buildWebSocketUri(
        42,
        'abc.jwt.token',
        baseUrl: 'http://10.0.2.2:8080/api',
      );
      expect(wsUri.scheme, 'ws');
      expect(wsUri.host, '10.0.2.2');
      expect(wsUri.port, 8080);
      expect(wsUri.path, '/ws/chat');
      expect(wsUri.queryParameters['rideId'], '42');
      expect(wsUri.queryParameters['token'], 'abc.jwt.token');

      final wssUri = ChatService.buildWebSocketUri(
        77,
        'prod.token',
        baseUrl: 'https://api.metersay.example/api',
      );
      expect(wssUri.scheme, 'wss');
      expect(wssUri.host, 'api.metersay.example');
      expect(wssUri.path, '/ws/chat');
      expect(wssUri.queryParameters['rideId'], '77');
    });

    test('ChatMessageModel parses customer and driver roles with statuses', () {
      final customerMsg = ChatMessageModel.fromJson({
        'id': 10,
        'rideId': 55,
        'senderId': 101,
        'senderName': 'Riya',
        'senderRole': 'customer',
        'content': 'Near main gate',
        'status': 'read',
        'createdAt': '2026-04-01T10:15:00',
      });
      expect(customerMsg.isFromCustomer, isTrue);
      expect(customerMsg.status, 'READ');

      final driverMsg = ChatMessageModel.fromJson({
        'id': 11,
        'rideId': 55,
        'senderId': 202,
        'senderName': 'Ramesh',
        'senderRole': 'DRIVER',
        'content': 'Reaching in 2 mins',
        'status': 'DELIVERED',
        'createdAt': '2026-04-01T10:16:00',
      });
      expect(driverMsg.isFromCustomer, isFalse);
      expect(driverMsg.status, 'DELIVERED');
    });
  });

  group('RideChatScreen', () {
    testWidgets('displays header, aligns customer right / driver left, shows read receipts, and sends message', (tester) async {
      final fakeChat = _FakeChatService(
        history: [
          ChatMessageModel(
            id: 1,
            rideId: 501,
            senderId: 202,
            senderName: 'Ramesh',
            senderRole: 'DRIVER',
            content: 'On my way',
            status: 'READ',
            createdAt: DateTime(2026, 4, 1, 10, 5),
          ),
          ChatMessageModel(
            id: 2,
            rideId: 501,
            senderId: 101,
            senderName: 'Customer',
            senderRole: 'CUSTOMER',
            content: 'Waiting at gate 2',
            status: 'DELIVERED',
            createdAt: DateTime(2026, 4, 1, 10, 6),
          ),
        ],
      );

      await tester.pumpWidget(
        _wrapWithApp(
          RideChatScreen(
            rideId: 501,
            driverName: 'Ramesh Kumar',
            autoNumber: 'MH 12 AB 4321',
            chatService: fakeChat,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ramesh Kumar'), findsOneWidget);
      expect(find.text('MH 12 AB 4321'), findsOneWidget);
      expect(find.text('On my way'), findsOneWidget);
      expect(find.text('Waiting at gate 2'), findsOneWidget);

      final driverAlign = tester.widget<Align>(
        find.ancestor(
          of: find.text('On my way'),
          matching: find.byWidgetPredicate(
            (w) => w is Align && (w.alignment == Alignment.centerLeft || w.alignment == Alignment.centerRight),
          ),
        ).last,
      );
      expect(driverAlign.alignment, Alignment.centerLeft);

      final customerAlign = tester.widget<Align>(
        find.ancestor(
          of: find.text('Waiting at gate 2'),
          matching: find.byWidgetPredicate(
            (w) => w is Align && (w.alignment == Alignment.centerLeft || w.alignment == Alignment.centerRight),
          ),
        ).last,
      );
      expect(customerAlign.alignment, Alignment.centerRight);

      // Customer message with DELIVERED status shows double check icon
      expect(find.byIcon(Icons.done_all), findsOneWidget);

      // Send a new message
      await tester.enterText(find.byType(TextField), 'Wearing blue jacket');
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();

      expect(fakeChat.sentMessages, ['Wearing blue jacket']);
      expect(find.text('Wearing blue jacket'), findsOneWidget);
      expect(find.byIcon(Icons.done), findsOneWidget);
    });
  });

  group('RiderAccepted Message & Call buttons', () {
    testWidgets('tapping Message opens RideChatScreen with rideId and driverName', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const RiderAccepted(
            rideId: 888,
            driverName: 'Suresh',
            driverPhoneNumber: '+91 9876543210',
            autoNumber: 'MH 12 XY 9999',
            pickupAddress: 'FC Road, Pune',
          ),
        ),
      );
      await tester.pump();

      await tester.ensureVisible(find.text('Message'));
      await tester.tap(find.text('Message'));
      await tester.pumpAndSettle();

      expect(find.byType(RideChatScreen), findsOneWidget);
      final chatScreen = tester.widget<RideChatScreen>(find.byType(RideChatScreen));
      expect(chatScreen.rideId, 888);
      expect(chatScreen.driverName, 'Suresh');
    });

    testWidgets('tapping Call launches native dialer with sanitized tel URI', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const RiderAccepted(
            rideId: 889,
            driverName: 'Suresh',
            driverPhoneNumber: '+91 98765-43210',
            autoNumber: 'MH 12 XY 9999',
            pickupAddress: 'FC Road, Pune',
          ),
        ),
      );
      await tester.pump();

      await tester.ensureVisible(find.text('Call'));
      await tester.tap(find.text('Call'));
      await tester.pump();

      expect(
        urlLauncherCalls.any(
          (call) =>
              (call.method == 'launch' || call.method == 'launchUrl') &&
              call.arguments.toString().contains('tel:+919876543210'),
        ),
        isTrue,
      );
    });

    testWidgets('tapping Call without driver phone number shows graceful snackbar', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const RiderAccepted(
            rideId: 890,
            driverName: 'Suresh',
            autoNumber: 'MH 12 XY 9999',
            pickupAddress: 'FC Road, Pune',
          ),
        ),
      );
      await tester.pump();

      await tester.ensureVisible(find.text('Call'));
      await tester.tap(find.text('Call'));
      await tester.pump();

      expect(find.text('Driver phone number is not available.'), findsOneWidget);
      expect(urlLauncherCalls, isEmpty);
    });
  });
}
