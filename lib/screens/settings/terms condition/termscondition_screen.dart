import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';

class TermsConditionsScreen extends StatefulWidget {
  const TermsConditionsScreen({super.key});

  @override
  State<TermsConditionsScreen> createState() =>
      _TermsConditionsScreenState();
}

class _TermsConditionsScreenState
    extends State<TermsConditionsScreen> {
  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);
  static const Color buttonColor = Color(0xFF4D4646);

  bool isAgreed = true;

  final List<Map<String, String>> terms = [
    {
      'title': '1. Introduction',
      'description':
      'Welcome to Metersay Driver. These Terms & Conditions govern your use of our platform. By using the app, you agree to comply with and be bound by these terms',
    },
    {
      'title': '2. Driver Responsibilities',
      'description':
      'Drivers must follow all traffic rules and regulations. You are responsible for providing accurate information and maintaining professional behavior at all times.',
    },
    {
      'title': '3. Ratings & Feedback',
      'description':
      'Customer reviews and feedback may be monitored through user feedback.',
    },
    {
      'title': '4. Cancellation Policy',
      'description':
      'Unnecessary cancellation of rides is not allowed. Repeated cancellations may affect your account status.',
    },
    {
      'title': '5. Account Suspension',
      'description':
      'Violation of any of these terms may result in temporary or permanent suspension of your account without prior notice.',
    },
    {
      'title': '6. Fare Policy',
      'description':
      'All rides must follow meter-based pricing only. Overcharging is strictly prohibited.',
    },
    {
      'title': '7. Privacy Policy',
      'description':
      'We respect your privacy and are committed to protecting your personal data in accordance with our Privacy Policy.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final double width = screenSize.width;
    final double height = screenSize.height;

    final double headerHeight =
    (height * 0.116).clamp(76.0, 110.0);

    final double footerHeight =
    (height * 0.116).clamp(76.0, 110.0);

    final double horizontalPadding =
    (width * 0.058).clamp(18.0, 30.0);

    final double titleSize =
    (width * 0.051).clamp(17.0, 22.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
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
                        horizontal: width * 0.18,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          context.tr('Terms & Conditions'),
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

            // ONLY THIS MIDDLE SECTION SCROLLS
            Expanded(
              child: ScrollConfiguration(
                behavior: const ScrollBehavior().copyWith(
                  scrollbars: false,
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    (width * 0.055).clamp(16.0, 28.0),
                    horizontalPadding,
                    20,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 850,
                      ),
                      child: Column(
                        children: List.generate(
                          terms.length,
                              (index) {
                            final term = terms[index];

                            return Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(
                                    left: (width * 0.08)
                                        .clamp(20.0, 36.0),
                                    right: 8,
                                    top: 8,
                                    bottom: 10,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.tr(term['title']!),
                                        style: TextStyle(
                                          fontFamily: 'Geologica',
                                          fontSize: (width * 0.031)
                                              .clamp(11.0, 14.0),
                                          fontWeight: FontWeight.w400,
                                          color: Colors.black,
                                        ),
                                      ),

                                      const SizedBox(height: 7),

                                      Text(
                                        context.tr(term['description']!),
                                        style: TextStyle(
                                          fontFamily: 'Geologica',
                                          fontSize: (width * 0.026)
                                              .clamp(9.0, 12.0),
                                          fontWeight: FontWeight.w300,
                                          height: 1.3,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                if (index != terms.length - 1)
                                  Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: Colors.black.withValues(
                                      alpha: 0.20,
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // FIXED CHECKBOX AND ACCEPT BUTTON
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: EdgeInsets.fromLTRB(
                (width * 0.035).clamp(12.0, 24.0),
                5,
                (width * 0.035).clamp(12.0, 24.0),
                16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 600,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      // CHECKBOX ROW
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Checkbox(
                            value: isAgreed,
                            activeColor: const Color(0xFF625B71),
                            onChanged: (value) {
                              setState(() {
                                isAgreed = value ?? false;
                              });
                            },
                            materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ),

                          const SizedBox(width: 4),

                          Expanded(
                            child: Text(
                              context.tr('I agree to the Terms & Conditions'),
                              maxLines: 2,
                              softWrap: true,
                              style: TextStyle(
                                fontFamily: 'Geologica',
                                fontSize: (width * 0.041)
                                    .clamp(13.0, 17.0),
                                fontWeight: FontWeight.w300,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // ACCEPT BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: (width * 0.084)
                            .clamp(34.0, 44.0),
                        child: ElevatedButton(
                          onPressed: isAgreed
                              ? () {
                            // Add next screen navigation here.
                          }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttonColor,
                            disabledBackgroundColor:
                            const Color(0xFFBDBDBD),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            context.tr('Accept & Continue'),
                            style: TextStyle(
                              fontFamily: 'Geologica',
                              fontSize: (width * 0.041)
                                  .clamp(13.0, 17.0),
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ),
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