import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/screens/settings/about_us/aboutussettings_screen.dart';
import 'package:metersay_app/screens/settings/change%20password%20screen/changepassword.dart';
import 'package:metersay_app/screens/settings/documents/documents_screen.dart';
import 'package:metersay_app/screens/settings/help_support/helpsupportsetting_screen.dart';
import 'package:metersay_app/screens/settings/language_setting/languagesetting_screen.dart';
import 'package:metersay_app/screens/settings/logout/logoutsetting_screen.dart';
import 'package:metersay_app/screens/settings/notification/notificationsetting_screen.dart';
import 'package:metersay_app/screens/settings/personalinfo/personalinfo_screen.dart';
import 'package:metersay_app/screens/settings/privacypolicy/privacypolicy_screen.dart';
import 'package:metersay_app/screens/settings/terms%20condition/termscondition_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final double width = screen.width;
    final double height = screen.height;

    final double headerHeight = (height * 0.116).clamp(76.0, 110.0);
    final double footerHeight = (height * 0.116).clamp(76.0, 110.0);
    final double horizontalPadding = (width * 0.058).clamp(18.0, 30.0);
    final double titleSize = (width * 0.051).clamp(17.0, 22.0);

    final List<Map<String, dynamic>> settingItems = [
      {
        'icon': Icons.person_outline,
        'title': 'Personal Information',
        'subtitle': 'Manage your personal profile and details',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PersonalInformationScreen()),
            ),
      },
      {
        'icon': Icons.lock_outline,
        'title': 'Change Password',
        'subtitle': 'Update your account security password',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
            ),
      },
      {
        'icon': Icons.folder_outlined,
        'title': 'Documents',
        'subtitle': 'Manage identity and verification documents',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DocumentsScreen()),
            ),
      },
      {
        'icon': Icons.notifications_none,
        'title': 'Notifications',
        'subtitle': 'Manage notification alerts and preferences',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NotificationsScreen()),
            ),
      },
      {
        'icon': Icons.language,
        'title': 'Language Settings',
        'subtitle': 'Select preferred application language',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LanguageScreen()),
            ),
      },
      {
        'icon': Icons.privacy_tip_outlined,
        'title': 'Privacy Policy',
        'subtitle': 'Read our privacy practices and data protection',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()),
            ),
      },
      {
        'icon': Icons.description_outlined,
        'title': 'Terms & Conditions',
        'subtitle': 'Review platform terms and user guidelines',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TermsConditionsScreen()),
            ),
      },
      {
        'icon': Icons.info_outline,
        'title': 'About Us',
        'subtitle': 'Learn more about MeterSay and our mission',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AboutUsScreen()),
            ),
      },
      {
        'icon': Icons.help_outline,
        'title': 'Help & Support',
        'subtitle': 'Get assistance for rides, account and FAQs',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HelpSupportScreen()),
            ),
      },
      {
        'icon': Icons.logout,
        'title': 'Log Out',
        'subtitle': 'Sign out from your customer account',
        'isDestructive': true,
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LogoutScreen()),
            ),
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox.expand(
        child: Column(
          children: [
            // FIXED HEADER
            SizedBox(
              width: double.infinity,
              height: headerHeight,
              child: ColoredBox(
                color: yellow,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: 8,
                      child: IconButton(
                        onPressed: () => Navigator.maybePop(context),
                        icon: Icon(
                          Icons.arrow_back,
                          size: (width * 0.085).clamp(27.0, 35.0),
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.18),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          context.tr('Settings'),
                          style: TextStyle(
                            fontFamily: 'Geologica',
                            fontSize: titleSize,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: width * 0.045,
                      child: Icon(
                        Icons.notifications_none,
                        size: (width * 0.09).clamp(29.0, 36.0),
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // SCROLLABLE LIST OF SETTINGS
            Expanded(
              child: ScrollConfiguration(
                behavior: const ScrollBehavior().copyWith(scrollbars: false),
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 16,
                  ),
                  itemCount: settingItems.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    thickness: 1,
                    color: Colors.black.withOpacity(0.08),
                  ),
                  itemBuilder: (context, index) {
                    final item = settingItems[index];
                    final bool isDestructive = item['isDestructive'] == true;

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDestructive
                              ? Colors.red.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          item['icon'] as IconData,
                          color: isDestructive ? Colors.red : Colors.black87,
                          size: 22,
                        ),
                      ),
                      title: Text(
                        context.tr(item['title'] as String),
                        style: TextStyle(
                          fontFamily: 'Geologica',
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: isDestructive ? Colors.red : Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        context.tr(item['subtitle'] as String),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Colors.black38,
                        size: 22,
                      ),
                      onTap: item['onTap'] as VoidCallback,
                    );
                  },
                ),
              ),
            ),

            // FIXED FOOTER
            Container(
              width: double.infinity,
              height: footerHeight,
              color: dark,
            ),
          ],
        ),
      ),
    );
  }
}
