import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/screens/settings/help_support/accountdeactivate_screen.dart';
import 'package:metersay_app/screens/settings/help_support/loginissueacc&pro_screen.dart';
import 'package:metersay_app/screens/settings/help_support/mobilenumberupdate_screen.dart';
import 'package:metersay_app/screens/settings/personalinfo/personalinfo_screen.dart';

class AccountProfileHelpScreen extends StatefulWidget {
  const AccountProfileHelpScreen({super.key});

  @override
  State<AccountProfileHelpScreen> createState() =>
      _AccountProfileHelpScreenState();
}

class _AccountProfileHelpScreenState
    extends State<AccountProfileHelpScreen> {

  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,

      body: LayoutBuilder(
        builder: (context, constraints) {

          final double screenWidth = constraints.maxWidth;
          final double screenHeight = constraints.maxHeight;

          // RESPONSIVE HEADER AND FOOTER
          final double headerHeight =
          (screenHeight * 0.116).clamp(76.0, 110.0);

          final double footerHeight =
          (screenHeight * 0.116).clamp(76.0, 110.0);

          final double headerTitleSize =
          (screenWidth * 0.051).clamp(17.0, 22.0);

          final double headerIconSize =
          (screenWidth * 0.085).clamp(27.0, 35.0);

          return Column(
            children: [

              // =====================================
              // PART 1A - FIXED HEADER
              // =====================================

              Container(
                width: double.infinity,
                height: headerHeight,
                color: yellow,

                child: Stack(
                  alignment: Alignment.center,
                  children: [

                    // BACK ICON
                    Positioned(
                      left: screenWidth * 0.025,
                      child: IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: Icon(
                          Icons.arrow_back,
                          size: headerIconSize,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    // HEADER TITLE
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.20,
                        ),
                        child: Text(
                          context.tr('Account & Profile'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Geologica',
                            fontSize: headerTitleSize,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),

                    // NOTIFICATION ICON
                    Positioned(
                      right: screenWidth * 0.025,
                      child: IconButton(
                        onPressed: () {
                          // Notification action can be added later.
                        },
                        icon: Icon(
                          Icons.notifications_none,
                          size: headerIconSize,
                          color: Colors.black,
                        ),
                      ),
                    ),

                  ],
                ),
              ),

              // =====================================
              // PART 1B - SCROLLABLE MIDDLE AREA
              // =====================================

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [


// =====================================
// PART 2 - HEADING AND SEARCH BAR
// =====================================

                      LayoutBuilder(
                        builder: (context, contentConstraints) {

                          final double width = contentConstraints.maxWidth;

                          final double headingSize =
                          (width * 0.051).clamp(17.0, 22.0);

                          final double descriptionSize =
                          (width * 0.031).clamp(11.0, 14.0);

                          final double horizontalPadding =
                          (width * 0.127).clamp(30.0, 55.0);

                          return Column(
                            children: [

                              // TOP SPACING
                              SizedBox(
                                height: (width * 0.061).clamp(20.0, 28.0),
                              ),

                              // HEADING
                              Text(
                                context.tr('Account & Profile Help'),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Geologica',
                                  fontSize: headingSize,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black,
                                ),
                              ),

                              SizedBox(height: 2),

                              // DESCRIPTION
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: horizontalPadding,
                                ),
                                child: Text(
                                  context.tr('Find solutions for issues related to your account and profile.'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: descriptionSize,
                                    fontWeight: FontWeight.w400,
                                    height: 1.25,
                                    color: Colors.black,
                                  ),
                                ),
                              ),

                              // SPACE BEFORE SEARCH BAR
                              SizedBox(
                                height: (width * 0.061).clamp(18.0, 25.0),
                              ),

                              // SEARCH BAR
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: (width * 0.127).clamp(30.0, 55.0),
                                ),
                                child: Container(
                                  width: double.infinity,
                                  height: (width * 0.099).clamp(38.0, 46.0),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: width * 0.03,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: Colors.black.withValues(alpha: 0.20),
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    children: [

                                      // SEARCH ICON
                                      Icon(
                                        Icons.search,
                                        size: (width * 0.085).clamp(25.0, 33.0),
                                        color: Colors.black,
                                      ),

                                      SizedBox(width: width * 0.06),

                                      // SEARCH INPUT
                                      Expanded(
                                        child: TextField(
                                          textAlign: TextAlign.center,
                                          textAlignVertical: TextAlignVertical.center,
                                          style: TextStyle(
                                            fontFamily: 'Geologica',
                                            fontSize: descriptionSize,
                                            color: Colors.black,

                                          ),
                                          decoration: InputDecoration(
                                            hintText:
                                            context.tr('Search account and profile issues....'),
                                            hintStyle: TextStyle(
                                              fontFamily: 'Geologica',
                                              fontSize: (width * 0.028).clamp(10.0, 12.0),
                                              fontWeight: FontWeight.w300,
                                              color: Colors.black,

                                            ),
                                            border: InputBorder.none,
                                            isDense: true,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                        ),
                                      ),

                                    ],
                                  ),
                                ),
                              ),

                              SizedBox(
                                height: (width * 0.045).clamp(14.0, 20.0),
                              ),

                            ],
                          );
                        },
                      ),


// =====================================
// PART 3 - COMMON ACCOUNT ISSUES
// =====================================

                      LayoutBuilder(
                        builder: (context, constraints) {

                          final double width = constraints.maxWidth;

                          final double sidePadding =
                          (width * 0.095).clamp(25.0, 45.0);

                          final double titleSize =
                          (width * 0.033).clamp(12.0, 15.0);

                          final double descriptionSize =
                          (width * 0.031).clamp(11.0, 14.0);

                          final List<Map<String, String>> issues = [
                            {
                              'title': 'Login Issues',
                              'description': 'Unable to login to your account?',
                            },
                            {
                              'title': 'Mobile Number update',
                              'description': 'Need to change your registered mobile number?',
                            },
                            {
                              'title': 'Email Address update',
                              'description': 'Need to change your registered email address?',
                            },
                            {
                              'title': 'Profile Information',
                              'description': 'Update your name, profile picture or other details.',
                            },
                            {
                              'title': 'Account Deactivation',
                              'description': 'Temporarily or permanently deactivate your account.',
                            },
                          ];

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              // SECTION HEADING
                              Padding(
                                padding: EdgeInsets.only(
                                  left: (width * 0.043).clamp(15.0, 22.0),
                                  top: 8,
                                  bottom: 10,
                                ),
                                child: Text(
                                  context.tr('Common Account Issues'),
                                  style: TextStyle(
                                    fontFamily: 'Geologica',
                                    fontSize: titleSize,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black,
                                  ),
                                ),
                              ),

                              // FIVE ISSUE ROWS
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: sidePadding,
                                ),
                                child: Column(
                                  children: List.generate(
                                    issues.length,
                                        (index) {

                                      final issue = issues[index];

                                      return Column(
                                        children: [

                                          InkWell(
                                            onTap: () {
                                              if (index == 0) {
                                                Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginIssuesScreen()));
                                              } else if (index == 1 || index == 2) {
                                                Navigator.push(context, MaterialPageRoute(builder: (context) => const MobileNumberUpdateScreen()));
                                              } else if (index == 3) {
                                                Navigator.push(context, MaterialPageRoute(builder: (context) => const PersonalInformationScreen()));
                                              } else if (index == 4) {
                                                Navigator.push(context, MaterialPageRoute(builder: (context) => const AccountDeactivationScreen()));
                                              }
                                            },
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: (width * 0.038)
                                                    .clamp(12.0, 17.0),
                                              ),
                                              child: Row(
                                                children: [

                                                  // ISSUE TITLE AND DESCRIPTION
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                      children: [

                                                        Text(
                                                          context.tr(issue['title']!),
                                                          style: TextStyle(
                                                            fontFamily: 'Inter',
                                                            fontSize: titleSize,
                                                            fontWeight: FontWeight.w700,
                                                            color: Colors.black,
                                                          ),
                                                        ),

                                                        const SizedBox(height: 3),

                                                        Text(
                                                          context.tr(issue['description']!),
                                                          style: TextStyle(
                                                            fontFamily: 'Inter',
                                                            fontSize: descriptionSize,
                                                            fontWeight: FontWeight.w300,
                                                            color: Colors.black,
                                                          ),
                                                        ),

                                                      ],
                                                    ),
                                                  ),

                                                  // RIGHT ARROW
                                                  Icon(
                                                    Icons.chevron_right,
                                                    size: (width * 0.055)
                                                        .clamp(19.0, 23.0),
                                                    color: Colors.black,
                                                  ),

                                                ],
                                              ),
                                            ),
                                          ),

                                          // DIVIDER
                                          if (index != issues.length - 1)
                                            Divider(
                                              height: 1,
                                              thickness: 1,
                                              color: Colors.black.withValues(
                                                alpha: 0.15,
                                              ),
                                            ),

                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ),

                            ],
                          );
                        },
                      ),

// SPACE AFTER ISSUE LIST
                      const SizedBox(height: 12),



// =====================================
// PART 4 - SUPPORT BOX
// =====================================

                      LayoutBuilder(
                        builder: (context, constraints) {

                          final double width = constraints.maxWidth;

                          final double horizontalPadding =
                          (width * 0.07).clamp(20.0, 32.0);

                          final double supportTextSize =
                          (width * 0.031).clamp(11.0, 14.0);

                          return Padding(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              4,
                              horizontalPadding,
                              16,
                            ),
                            child: Container(
                              width: double.infinity,

                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.black.withValues(alpha: 0.20),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),

                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [

                                  // FIRST ROW - CHAT SUPPORT
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: width * 0.025,
                                      vertical: width * 0.025,
                                    ),
                                    child: Row(
                                      children: [

                                        Icon(
                                          Icons.headset_mic_outlined,
                                          size: (width * 0.065).clamp(20.0, 26.0),
                                          color: Colors.black,
                                        ),

                                        SizedBox(width: width * 0.03),

                                        Expanded(
                                          child: Text(
                                            context.tr('Still need help?'),
                                            style: TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: supportTextSize,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),

                                        // CHAT BUTTON - CONTENT BASED SIZE
                                        ElevatedButton(
                                          onPressed: () {
                                            // Chat functionality can be connected later.
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF4C4545),
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: width * 0.03,
                                              vertical: width * 0.012,
                                            ),
                                            minimumSize: Size.zero,
                                            tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                            visualDensity: VisualDensity.compact,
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

                                  // DIVIDER
                                  Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: Colors.black.withValues(alpha: 0.15),
                                  ),

                                  // SECOND ROW - EMAIL SUPPORT
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: width * 0.025,
                                      vertical: width * 0.018,
                                    ),
                                    child: Row(
                                      children: [

                                        Icon(
                                          Icons.mail_outline,
                                          size: (width * 0.06).clamp(19.0, 24.0),
                                          color: Colors.black,
                                        ),

                                        SizedBox(width: width * 0.038),

                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [

                                            Text(
                                              context.tr('Email us'),
                                              style: TextStyle(
                                                fontFamily: 'Geologica',
                                                fontSize: (width * 0.028).clamp(10.0, 13.0),
                                                fontWeight: FontWeight.w400,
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

                                      ],
                                    ),
                                  ),

                                ],
                              ),
                            ),
                          );
                        },
                      ),

                    ],
                  ),
                ),
              ),

              // =====================================
              // PART 1C - FIXED FOOTER
              // =====================================

              Container(
                width: double.infinity,
                height: footerHeight,
                color: dark,
              ),

            ],
          );
        },
      ),
    );
  }
}