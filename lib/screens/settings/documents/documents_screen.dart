import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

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

    final List<Map<String, dynamic>> docs = [
      {
        'title': 'Identity Verification',
        'subtitle': 'Government ID / Aadhaar card for secure rides',
        'icon': Icons.badge_outlined,
        'status': 'Verified',
        'isVerified': true,
      },
      {
        'title': 'Emergency Contact',
        'subtitle': 'Primary contact for SOS safety features',
        'icon': Icons.contact_phone_outlined,
        'status': 'Added',
        'isVerified': true,
      },
      {
        'title': 'Saved Addresses',
        'subtitle': 'Home and work locations for faster booking',
        'icon': Icons.home_work_outlined,
        'status': 'Configured',
        'isVerified': true,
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
                          context.tr('Documents'),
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

            // MIDDLE CONTENT
            Expanded(
              child: ScrollConfiguration(
                behavior: const ScrollBehavior().copyWith(scrollbars: false),
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 20,
                  ),
                  itemCount: docs.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.black12),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              doc['icon'] as IconData,
                              color: const Color(0xFF2E7D32),
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr(doc['title'] as String),
                                  style: const TextStyle(
                                    fontFamily: 'Geologica',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  context.tr(doc['subtitle'] as String),
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              context.tr(doc['status'] as String),
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ),
                        ],
                      ),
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
