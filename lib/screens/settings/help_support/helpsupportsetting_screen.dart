import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/screens/settings/help_support/accountprofile_screen.dart';
import 'package:metersay_app/screens/settings/help_support/promotion_offerscreen.dart';
import 'package:metersay_app/screens/settings/help_support/riderelatedissuehelpsupport_screen.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);
  static const Color buttonColor = Color(0xFF4C4545);
  static const Color lineColor = Color(0xFFD6D6D6);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;

    final headerHeight = (height * 0.116).clamp(76.0, 110.0);
    final footerHeight = (height * 0.116).clamp(76.0, 110.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [

          // FIXED HEADER
          SizedBox(
            height: headerHeight,
            width: double.infinity,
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
                    padding: EdgeInsets.symmetric(horizontal: width * 0.20),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        context.tr('Help & Support'),
                        style: TextStyle(
                          fontFamily: 'Geologica',
                          fontSize: (width * 0.051).clamp(17.0, 22.0),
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                return ScrollConfiguration(
                  behavior: const ScrollBehavior().copyWith(
                    scrollbars: false,
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 600),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: (width * 0.071).clamp(20.0, 35.0),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                SizedBox(
                                  height: (width * 0.06).clamp(18.0, 25.0),
                                ),

                                // HELP ICON
                                Center(
                                  child: Icon(
                                    Icons.support_agent,
                                    size: (width * 0.12).clamp(42.0, 52.0),
                                    color: Colors.black,
                                  ),
                                ),

                                const SizedBox(height: 15),

                                // WELCOME TEXT
                                Center(
                                  child: Text(
                                    context.tr("We're here to help you!"),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Geologica',
                                      fontSize: (width * 0.036).clamp(13.0, 16.0),
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Center(
                                  child: Text(
                                    context.tr('Get support for your queries and concerns.'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: (width * 0.031).clamp(11.0, 14.0),
                                      fontWeight: FontWeight.w400,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),

                                SizedBox(
                                  height: (width * 0.065).clamp(20.0, 28.0),
                                ),

                                // QUICK HELP HEADING
                                Text(
                                  context.tr('Quick Help'),
                                  style: TextStyle(
                                    fontFamily: 'Geologica',
                                    fontSize: (width * 0.051).clamp(17.0, 22.0),
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black,
                                  ),
                                ),

                                const SizedBox(height: 15),

                                // QUICK HELP OPTIONS
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    _quickHelpItem(
                                      icon: Icons.fact_check_outlined,
                                      label: context.tr("FAQ's"),
                                      onTap: () {},
                                      width: width,
                                    ),
                                    _quickHelpItem(
                                      icon: Icons.local_taxi,
                                      label: context.tr('Trips'),
                                      onTap: () {},
                                      width: width,
                                    ),
                                    _quickHelpItem(
                                      icon: Icons.account_circle,
                                      label: context.tr('Account'),
                                      onTap: () {},
                                      width: width,
                                      iconColor: const Color(0xFF1877F2),
                                    ),
                                  ],
                                ),

                                SizedBox(
                                  height: (width * 0.085).clamp(25.0, 36.0),
                                ),

                                // POPULAR TOPICS
                                Text(
                                  context.tr('Popular Topics'),
                                  style: TextStyle(
                                    fontFamily: 'Geologica',
                                    fontSize: (width * 0.051).clamp(17.0, 22.0),
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                _topicItem(
                                  context.tr('Ride Related Issues'),
                                  context.tr('Issues during booking, ride, or drop-off?'),
                                  () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const RideRelatedIssuesScreen(),
                                      ),
                                    );
                                  },
                                ),

                                _topicItem(
                                  context.tr('Account & Profile'),
                                  context.tr('Update info, change password, or verify account.'),
                                  () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const AccountProfileHelpScreen(),
                                      ),
                                    );
                                  },
                                ),

                                _topicItem(
                                  context.tr('Promotions & Offers'),
                                  context.tr('Have questions about offers or discounts?'),
                                  () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const PromotionsOffersHelpScreen(),
                                      ),
                                    );
                                  },
                                ),

                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // FIXED CHAT AND EMAIL SUPPORT BOX
          Padding(
            padding: EdgeInsets.fromLTRB(
              (width * 0.071).clamp(20.0, 35.0),
              8,
              (width * 0.061).clamp(18.0, 32.0),
              0,
            ),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Colors.black.withValues(alpha: 0.20),
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // CHAT ROW
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 9,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.support_agent,
                          size: (width * 0.065).clamp(22.0, 28.0),
                          color: Colors.black,
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            context.tr('Still need help?'),
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: (width * 0.031).clamp(11.0, 14.0),
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),

                        ElevatedButton(
                          onPressed: () {
                            // Connect Chat Support here.
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttonColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 5,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          child: Text(
                            context.tr('Chat with Us'),
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: (width * 0.023).clamp(8.0, 10.0),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Divider(
                    height: 1,
                    thickness: 1,
                    color: Colors.black.withValues(alpha: 0.15),
                  ),

                  // EMAIL ROW
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.mail_outline,
                          size: 21,
                          color: Colors.black,
                        ),

                        const SizedBox(width: 18),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr('Email us'),
                                style: TextStyle(
                                  fontFamily: 'Geologica',
                                  fontSize: (width * 0.028).clamp(10.0, 13.0),
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                'Support@metersay.com',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: (width * 0.021).clamp(7.0, 9.0),
                                  fontWeight: FontWeight.w300,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Icon(
                          Icons.chevron_right,
                          size: 19,
                          color: Colors.black,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 39),

          // FIXED FOOTER
          Container(
            width: double.infinity,
            height: footerHeight,
            color: dark,
          ),
        ],
      ),
    );
  }

  // QUICK HELP ITEM
  Widget _quickHelpItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required double width,
    Color iconColor = Colors.black,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Icon(
              icon,
              size: (width * 0.09).clamp(28.0, 38.0),
              color: iconColor,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Geologica',
                fontSize: (width * 0.036).clamp(12.0, 15.0),
                fontWeight: FontWeight.w300,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // POPULAR TOPIC ROW
  Widget _topicItem(
      String title,
      String description,
      VoidCallback onTap,
      ) {
    return Column(
      children: [
        Divider(
          height: 1,
          thickness: 1,
          color: lineColor,
        ),

        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 9,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w300,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: Colors.black,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}