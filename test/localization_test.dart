import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/screens/createaccount_screen.dart';
import 'package:metersay_app/screens/settings/about_us/aboutussettings_screen.dart';
import 'package:metersay_app/screens/settings/documents/documents_screen.dart';
import 'package:metersay_app/screens/settings/help_support/helpsupportsetting_screen.dart';
import 'package:metersay_app/screens/settings/language_setting/languagesetting_screen.dart';
import 'package:metersay_app/screens/settings/logout/logoutsetting_screen.dart';
import 'package:metersay_app/services/locale_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildLocalizedApp(Widget home) {
  return ValueListenableBuilder<Locale>(
    valueListenable: LocaleService.instance.localeNotifier,
    builder: (context, locale, _) {
      return MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: home,
      );
    },
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocaleService.instance.setLocale('en');
  });

  test('LocaleService normalizes language names and codes accurately', () {
    expect(LocaleService.normalizeCode(null), 'en');
    expect(LocaleService.normalizeCode('unknown'), 'en');
    expect(LocaleService.normalizeCode('English'), 'en');
    expect(LocaleService.normalizeCode('hi'), 'hi');
    expect(LocaleService.normalizeCode('Hindi'), 'hi');
    expect(LocaleService.normalizeCode('हिन्दी'), 'hi');
    expect(LocaleService.normalizeCode('हिंदी'), 'hi');
    expect(LocaleService.normalizeCode('mr'), 'mr');
    expect(LocaleService.normalizeCode('Marathi'), 'mr');
    expect(LocaleService.normalizeCode('मराठी'), 'mr');

    expect(LocaleService.displayNameForCode('en'), 'English');
    expect(LocaleService.displayNameForCode('hi'), 'हिन्दी');
    expect(LocaleService.displayNameForCode('mr'), 'मराठी');
  });

  test('LocaleService persists and restores saved locale', () async {
    await LocaleService.instance.setLocale('mr');
    expect(LocaleService.instance.currentLanguageCode, 'mr');

    // Reset notifier temporarily and reload from SharedPreferences
    LocaleService.instance.localeNotifier.value = const Locale('en');
    await LocaleService.instance.loadSavedLocale();
    expect(LocaleService.instance.currentLanguageCode, 'mr');
  });

  test('AppLocalizations translates key phrases in English, Hindi, Marathi', () {
    const en = AppLocalizations(Locale('en'));
    const hi = AppLocalizations(Locale('hi'));
    const mr = AppLocalizations(Locale('mr'));

    expect(en.tr('Settings'), 'Settings');
    expect(hi.tr('Settings'), 'सेटिंग्स');
    expect(mr.tr('Settings'), 'सेटिंग्ज');

    expect(hi.tr('Find Rickshaw'), 'रिक्शा खोजें');
    expect(mr.tr('Find Rickshaw'), 'रिक्षा शोधा');

    expect(hi.tr('Help & Support'), 'सहायता और समर्थन');
    expect(mr.tr('Help & Support'), 'मदत आणि सहाय्य');
  });

  testWidgets('Immediate live refresh across English, Hindi, Marathi on HomeScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(480, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildLocalizedApp(const HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    await LocaleService.instance.setLocale('hi');
    await tester.pumpAndSettle();

    expect(find.text('लॉगिन'), findsOneWidget);
    expect(find.text('खाता बनाएँ'), findsOneWidget);

    await LocaleService.instance.setLocale('mr');
    await tester.pumpAndSettle();

    expect(find.text('लॉगिन'), findsOneWidget);
    expect(find.text('खाते तयार करा'), findsOneWidget);
  });

  testWidgets('LanguageScreen switches app locale immediately on tap',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(480, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildLocalizedApp(const LanguageScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Select your preferred language'), findsOneWidget);

    await tester.tap(find.text('हिंदी'));
    await tester.pumpAndSettle();
    expect(LocaleService.instance.currentLanguageCode, 'hi');
    expect(find.text('अपनी पसंदीदा भाषा चुनें'), findsOneWidget);

    await tester.tap(find.text('मराठी'));
    await tester.pumpAndSettle();
    expect(LocaleService.instance.currentLanguageCode, 'mr');
    expect(find.text('तुमची पसंतीची भाषा निवडा'), findsOneWidget);
  });

  testWidgets('Settings & Help subscreens render cleanly in Marathi and Hindi',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(480, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await LocaleService.instance.setLocale('mr');

    await tester.pumpWidget(_buildLocalizedApp(const DocumentsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('दस्तऐवज'), findsOneWidget);

    await tester.pumpWidget(_buildLocalizedApp(const LogoutScreen()));
    await tester.pumpAndSettle();
    expect(find.text('लॉग आउट!'), findsOneWidget);

    await LocaleService.instance.setLocale('hi');
    await tester.pumpWidget(_buildLocalizedApp(const AboutUsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('हमारे बारे में!'), findsOneWidget);

    await tester.pumpWidget(_buildLocalizedApp(const HelpSupportScreen()));
    await tester.pumpAndSettle();
    expect(find.text('सहायता और समर्थन'), findsOneWidget);
  });
}
