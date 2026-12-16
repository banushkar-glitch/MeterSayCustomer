import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metersay_app/services/api_config.dart';
import 'package:metersay_app/widgets/profile_avatar.dart';

void main() {
  test('ApiConfig.resolveImageUrl resolves relative paths and preserves full URLs', () {
    ApiConfig.setActiveBaseUrl('http://192.168.1.8:8080/api');

    expect(ApiConfig.resolveImageUrl(null), isNull);
    expect(ApiConfig.resolveImageUrl('   '), isNull);
    expect(
      ApiConfig.resolveImageUrl('/uploads/profile-photos/user_1.jpg'),
      'http://192.168.1.8:8080/uploads/profile-photos/user_1.jpg',
    );
    expect(
      ApiConfig.resolveImageUrl('uploads/profile-photos/user_1.jpg'),
      'http://192.168.1.8:8080/uploads/profile-photos/user_1.jpg',
    );
    expect(
      ApiConfig.resolveImageUrl('https://cdn.example.com/driver.png'),
      'https://cdn.example.com/driver.png',
    );
  });

  testWidgets('ProfileAvatar renders placeholder when photoUrl is null or empty',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ProfileAvatar(
            photoUrl: null,
            width: 60,
            height: 60,
            placeholder: Icon(Icons.person, key: Key('default_placeholder')),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('default_placeholder')), findsOneWidget);
  });
}
