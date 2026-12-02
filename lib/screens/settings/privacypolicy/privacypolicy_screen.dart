import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);
  static const Color buttonColor = Color(0xFF4C4545);

  final List<Map<String, String>> sections = const [
    {
      'title': 'Information we collect',
      'description':
      'We collect personal information that you provide to us, such as your name, phone number, email address, and location when you use our services.',
    },
    {
      'title': 'How we use your information',
      'description':
      'We use your information to provide, maintain and improve our services, to communicate with you and to ensure safety and security.',
    },
    {
      'title': 'Information Sharing',
      'description':
      'We do not sell your personal data. We may share your information with trusted service providers only to deliver our services and comply with legal obligations.',
    },
    {
      'title': 'Data Security',
      'description':
      'We implement industry-standard security measures to protect your data from unauthorized access, misuse or any disclosure.',
    },
    {
      'title': 'Your Choices',
      'description':
      'You can update your information, manage your preferences and delete your account at any time through the app settings.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final double width = screen.width;
    final double height = screen.height;

    final double headerHeight =
    (height * 0.116).clamp(76.0, 110.0);

    final double footerHeight =
    (height * 0.116).clamp(76.0, 110.0);

    final double horizontalPadding =
    (width * 0.074).clamp(20.0, 36.0);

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
                        onPressed: () {
                          Navigator.maybePop(context);
                        },
                        icon: Icon(
                          Icons.arrow_back,
                          size: (width * 0.085).clamp(27.0, 35.0),
                          color: Colors.black,
                        ),
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.20,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          context.tr('Privacy Policy'),
                          style: TextStyle(
                            fontFamily: 'Geologica',
                            fontSize:
                            (width * 0.051).clamp(17.0, 22.0),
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

            // SCROLLABLE MIDDLE CONTENT
            Expanded(
              child: ScrollConfiguration(
                behavior: const ScrollBehavior().copyWith(
                  scrollbars: false,
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    0,
                    horizontalPadding,
                    20,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 850,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // LAST UPDATED
                          Padding(
                            padding: EdgeInsets.only(
                              top: (width * 0.105).clamp(25.0, 42.0),
                              bottom: 13,
                            ),
                            child: Text(
                              context.tr('Last Updated :05 May 2026'),
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize:
                                (width * 0.031).clamp(11.0, 14.0),
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),

                          Divider(
                            height: 1,
                            thickness: 1,
                            color: Colors.black.withValues(alpha: 0.20),
                          ),

                          // PRIVACY POLICY SECTIONS
                          ...List.generate(sections.length, (index) {
                            final section = sections[index];

                            return Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [

                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical:
                                    (width * 0.032).clamp(10.0, 15.0),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [

                                      Text(
                                        context.tr(section['title']!),
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: (width * 0.031)
                                              .clamp(11.0, 14.0),
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                        ),
                                      ),

                                      SizedBox(
                                        height: (width * 0.032)
                                            .clamp(10.0, 14.0),
                                      ),

                                      Text(
                                        context.tr(section['description']!),
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: (width * 0.031)
                                              .clamp(11.0, 14.0),
                                          fontWeight: FontWeight.w400,
                                          height: 1.25,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: Colors.black.withValues(
                                    alpha: 0.20,
                                  ),
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // FIXED QUESTIONS AND CONCERNS SECTION
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: (width * 0.075).clamp(20.0, 36.0),
                vertical: (width * 0.045).clamp(14.0, 20.0),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 850,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Divider(
                        height: 1,
                        thickness: 1,
                        color: Colors.black.withValues(alpha: 0.20),
                      ),

                      SizedBox(height: 14),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [

                          Icon(
                            Icons.support_agent,
                            size: (width * 0.065).clamp(23.0, 30.0),
                            color: Colors.black,
                          ),

                          SizedBox(width: width * 0.035),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [

                                Text(
                                  context.tr('Questions or Concerns?'),
                                  style: TextStyle(
                                    fontFamily: 'Geologica',
                                    fontSize: (width * 0.026)
                                        .clamp(9.0, 12.0),
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black,
                                  ),
                                ),

                                SizedBox(height: 2),

                                Text(
                                  context.tr('Contact our support team at\nsupport@metersay.com'),
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: (width * 0.023)
                                        .clamp(8.0, 10.0),
                                    fontWeight: FontWeight.w300,
                                    height: 1.2,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(width: 8),

                          SizedBox(
                            height: (width * 0.059)
                                .clamp(23.0, 30.0),
                            child: ElevatedButton(
                              onPressed: () {
                                // Add Contact Us action here.
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: buttonColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(
                                  horizontal:
                                  (width * 0.025).clamp(9.0, 14.0),
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(5),
                                ),
                              ),
                              child: Text(
                                context.tr('Contact Us'),
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: (width * 0.023)
                                      .clamp(8.0, 10.0),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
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