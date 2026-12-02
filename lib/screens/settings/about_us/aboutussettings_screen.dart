import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);

  final List<Map<String, String>> aboutSections = const [
    {
      'title': 'Who We Are',
      'description':
      'Metersay is a technology-driven platform connecting riders with professional drivers for safe, reliable and affordable journeys.',
    },
    {
      'title': 'Our Mission',
      'description':
      'To make every ride convenient, comfortable and accessible while creating opportunities for drivers to earn and grow.',
    },
    {
      'title': 'Our Vision',
      'description':
      'To become the most trusted mobility platform that drives positive change in the way people and cities move.',
    },
    {
      'title': 'Our Values',
      'description':
      'We prioritize the safety of our riders and drivers, We believe in transparency and honest service, Our customers are at the heart of everything we do.',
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
                          context.tr('About us!'),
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
                    24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 850,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [

                          // LOGO
                          SizedBox(
                            height: (width * 0.08).clamp(10.0, 25.0),
                          ),

                          SizedBox(
                            width: (width * 0.415).clamp(125.0, 190.0),
                            height: (width * 0.415).clamp(125.0, 190.0),
                            child: Image.asset(
                              'assets/logo.png',
                              fit: BoxFit.contain,
                            ),
                          ),

                          const SizedBox(height: 4),

                          // TAGLINE
                          Text(
                            context.tr('Driven by Trust. Powered by Technology.'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize:
                              (width * 0.031).clamp(11.0, 14.0),
                              fontWeight: FontWeight.w400,
                              color: Colors.black,
                            ),
                          ),

                          SizedBox(
                            height: (width * 0.065)
                                .clamp(20.0, 30.0),
                          ),

                          // ABOUT SECTIONS
                          ...List.generate(
                            aboutSections.length,
                                (index) {
                              final section = aboutSections[index];

                              return Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [

                                  Padding(
                                    padding: EdgeInsets.only(
                                      top: index == 0 ? 0 : 10,
                                      bottom: 5,
                                    ),
                                    child: Text(
                                      context.tr(section['title']!),
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: (width * 0.031)
                                            .clamp(11.0, 14.0),
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),

                                  Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 12,
                                    ),
                                    child: Text(
                                      context.tr(section['description']!),
                                      textAlign: TextAlign.left,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: (width * 0.031)
                                            .clamp(11.0, 14.0),
                                        fontWeight: FontWeight.w300,
                                        height: 1.25,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),

                                  if (index !=
                                      aboutSections.length - 1)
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
                        ],
                      ),
                    ),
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