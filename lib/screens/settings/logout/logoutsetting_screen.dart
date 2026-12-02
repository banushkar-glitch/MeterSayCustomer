import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/screens/loginscreen.dart';
import 'package:metersay_app/services/auth_service.dart';

class LogoutScreen extends StatelessWidget {
  const LogoutScreen({super.key});

  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);
  static const Color buttonColor = Color(0xFF4C4545);

  // Connect your logout API here.
  Future<void> logout(BuildContext context) async {
    await AuthService().logout();
    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final double width = screen.width;
    final double height = screen.height;

    final double headerHeight =
    (height * 0.116).clamp(76.0, 110.0);

    final double footerHeight =
    (height * 0.116).clamp(76.0, 110.0);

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
                          context.tr('Log Out!'),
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

            // RESPONSIVE SCROLLABLE MIDDLE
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
                            constraints: const BoxConstraints(
                              maxWidth: 600,
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal:
                                (width * 0.066).clamp(20.0, 36.0),
                                vertical: 0,
                              ),
                              child: Column(
                                mainAxisAlignment:
                                MainAxisAlignment.start,
                                children: [

                                  SizedBox(
                                    height:
                                    (height * 0.07).clamp(28.0, 60.0),
                                  ),

                                  // LOGOUT ICON
                                  Icon(
                                    Icons.logout,
                                    size: (width * 0.16)
                                        .clamp(48.0, 68.0),
                                    color: Colors.red,
                                  ),

                                  SizedBox(
                                    height:
                                    (height * 0.035).clamp(18.0, 30.0),
                                  ),

                                  // LOGOUT TITLE
                                  Text(
                                    context.tr('Log Out'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Geologica',
                                      fontSize: (width * 0.061)
                                          .clamp(20.0, 26.0),
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),

                                  SizedBox(
                                    height:
                                    (height * 0.038).clamp(20.0, 32.0),
                                  ),

                                  // CONFIRMATION MESSAGE
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal:
                                      (width * 0.045).clamp(12.0, 24.0),
                                    ),
                                    child: Text(
                                      context.tr(
                                        "Are you sure you want to log out?\n"
                                            "You'll need to log in again to access "
                                            "your account.",
                                      ),
                                      textAlign: TextAlign.left,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: (width * 0.041)
                                            .clamp(13.0, 17.0),
                                        fontWeight: FontWeight.w700,
                                        height: 1.3,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),

                                  SizedBox(
                                    height:
                                    (height * 0.105).clamp(45.0, 90.0),
                                  ),

                                  // YES, LOG OUT BUTTON
                                  SizedBox(
                                    width: double.infinity,
                                    height:
                                    (height * 0.068).clamp(48.0, 60.0),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        logout(context);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: buttonColor,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: Text(
                                        context.tr('Yes ,Log Out'),
                                        style: TextStyle(
                                          fontFamily: 'Geologica',
                                          fontSize: (width * 0.056)
                                              .clamp(17.0, 23.0),
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ),

                                  SizedBox(
                                    height:
                                    (height * 0.035).clamp(18.0, 32.0),
                                  ),

                                  // CANCEL BUTTON
                                  TextButton(
                                    onPressed: () {
                                      Navigator.maybePop(context);
                                    },
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.black,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 25,
                                        vertical: 8,
                                      ),
                                    ),
                                    child: Text(
                                      context.tr('Cancel'),
                                      style: TextStyle(
                                        fontFamily: 'Geologica',
                                        fontSize: (width * 0.056)
                                            .clamp(17.0, 23.0),
                                        fontWeight: FontWeight.w400,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 25),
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