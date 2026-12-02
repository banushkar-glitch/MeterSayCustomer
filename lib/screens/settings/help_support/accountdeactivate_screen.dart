import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';

class AccountDeactivationScreen extends StatefulWidget {
  const AccountDeactivationScreen({super.key});

  @override
  State<AccountDeactivationScreen> createState() =>
      _AccountDeactivationScreenState();
}

class _AccountDeactivationScreenState
    extends State<AccountDeactivationScreen> {
  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);

  static const double maxContentWidth = 600.0;

  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';

  final List<Map<String, String>> steps = [
    {
      'title': 'Step 1',
      'description': 'Go to Profile Account Settings.',
    },
    {
      'title': 'Step 2',
      'description': 'Tap on "Account Deactivation"',
    },
    {
      'title': 'Step 3',
      'description': 'Select a reason for deactivation',
    },
    {
      'title': 'Step 4',
      'description': 'Review important information before proceeding',
    },
    {
      'title': 'Step 5',
      'description': 'Confirm your request to deactivate your account.',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double screenWidth = constraints.maxWidth;
          final double screenHeight = constraints.maxHeight;

          final double headerHeight =
          (screenHeight * 0.116).clamp(76.0, 99.0);

          final double footerHeight =
          (screenHeight * 0.116).clamp(76.0, 99.0);

          // SAME MAXIMUM WIDTH FOR MIDDLE AND SUPPORT BOX
          final double contentWidth =
          screenWidth > maxContentWidth
              ? maxContentWidth
              : screenWidth;

          return Column(
            children: [
              // FIXED FULL-WIDTH HEADER
              _buildHeader(screenWidth, headerHeight),

              // SCROLLABLE MIDDLE CONTENT
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: contentWidth,
                    height: double.infinity,
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context).copyWith(
                        scrollbars: false,
                      ),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: _buildMainContent(contentWidth),
                      ),
                    ),
                  ),
                ),
              ),

              // FIXED SUPPORT BOX
              Center(
                child: SizedBox(
                  width: contentWidth,
                  child: _buildSupportBox(contentWidth),
                ),
              ),

              // FIXED FULL-WIDTH FOOTER
              _buildFooter(footerHeight),
            ],
          );
        },
      ),
    );
  }

  // HEADER
  Widget _buildHeader(double width, double height) {
    return Container(
      width: double.infinity,
      height: height,
      color: yellow,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: width * 0.025,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(
                Icons.arrow_back,
                size: (width * 0.085).clamp(27.0, 35.0),
                color: Colors.black,
              ),
            ),
          ),

          Text(
            context.tr('Account Deactivation'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Geologica',
              fontSize: (width * 0.051).clamp(17.0, 22.0),
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),

          Positioned(
            right: width * 0.055,
            child: Icon(
              Icons.notifications_none,
              size: (width * 0.09).clamp(28.0, 36.0),
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // SCROLLABLE MIDDLE CONTENT
  Widget _buildMainContent(double width) {
    final double sidePadding =
    (width * 0.087).clamp(22.0, 45.0);

    // FILTER STEPS USING SEARCH
    final List<Map<String, String>> filteredSteps =
    steps.where((step) {
      final String rawTitle = step['title']!.toLowerCase();
      final String rawDescription = step['description']!.toLowerCase();
      final String trTitle = context.tr(step['title']!).toLowerCase();
      final String trDescription = context.tr(step['description']!).toLowerCase();

      return rawTitle.contains(searchQuery) ||
          rawDescription.contains(searchQuery) ||
          trTitle.contains(searchQuery) ||
          trDescription.contains(searchQuery);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          height: (width * 0.071).clamp(20.0, 28.0),
        ),

        // MAIN HEADING
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            context.tr('Want to deactivate your account?'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Geologica',
              fontSize: (width * 0.051).clamp(17.0, 22.0),
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),
        ),

        const SizedBox(height: 3),

        // DESCRIPTION
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sidePadding * 0.65,
          ),
          child: Text(
            context.tr("We're here to help you understand how to deactivate your account."),
            textAlign: TextAlign.left,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: (width * 0.031).clamp(11.0, 14.0),
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),
        ),

        SizedBox(
          height: (width * 0.056).clamp(18.0, 25.0),
        ),

        // SEARCH BAR
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: (width * 0.115).clamp(25.0, 55.0),
          ),
          child: Container(
            height: (width * 0.099).clamp(38.0, 46.0),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: Colors.black.withValues(alpha: 0.20),
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                SizedBox(width: width * 0.025),

                Icon(
                  Icons.search,
                  size: (width * 0.055).clamp(20.0, 25.0),
                  color: Colors.black,
                ),

                SizedBox(width: width * 0.035),

                Expanded(
                  child: TextField(
                    controller: searchController,
                    textAlignVertical: TextAlignVertical.center,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value.toLowerCase().trim();
                      });
                    },
                    style: const TextStyle(
                      fontFamily: 'Geologica',
                      fontSize: 11,
                    ),
                    decoration: InputDecoration(
                      hintText: context.tr('Search account deactivation issues...'),
                      hintStyle: const TextStyle(
                        fontFamily: 'Geologica',
                        fontSize: 11,
                        fontWeight: FontWeight.w300,
                        color: Colors.black,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),

                SizedBox(width: width * 0.025),
              ],
            ),
          ),
        ),

        SizedBox(
          height: (width * 0.056).clamp(20.0, 28.0),
        ),

        // SECTION TITLE
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: (width * 0.036).clamp(14.0, 22.0),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              context.tr('How to Deactivate Your Account'),
              style: TextStyle(
                fontFamily: 'Geologica',
                fontSize: (width * 0.033).clamp(12.0, 15.0),
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // FILTERED DEACTIVATION STEPS
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sidePadding * 0.80,
          ),
          child: Column(
            children: [
              if (filteredSteps.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(25),
                  child: Text(
                    context.tr('No matching steps found'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                )
              else
                ...List.generate(filteredSteps.length, (index) {
                  final step = filteredSteps[index];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical:
                            (width * 0.033).clamp(12.0, 17.0),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                context.tr(step['title']!),
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                              ),

                              const SizedBox(height: 2),

                              Text(
                                context.tr(step['description']!),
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
                      ),

                      if (index != filteredSteps.length - 1)
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: Colors.black.withValues(alpha: 0.15),
                        ),
                    ],
                  );
                }),
            ],
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  // FIXED SUPPORT BOX
  Widget _buildSupportBox(double width) {
    final double horizontalMargin =
    (width * 0.061).clamp(16.0, 35.0);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalMargin,
        0,
        horizontalMargin,
        16,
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
            SizedBox(
              height: 42,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.025,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.headset_mic_outlined,
                      size: (width * 0.065).clamp(21.0, 27.0),
                      color: Colors.black,
                    ),

                    SizedBox(width: width * 0.035),

                    Expanded(
                      child: Text(
                        context.tr('Still need help?'),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize:
                          (width * 0.031).clamp(11.0, 14.0),
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    ElevatedButton(
                      onPressed: () {
                        // Add chat support action here.
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4C4545),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(
                          horizontal: width * 0.04,
                          vertical: 5,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize:
                        MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      child: Text(
                        context.tr('Chat with Us'),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize:
                          (width * 0.023).clamp(8.0, 10.0),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Divider(
              height: 1,
              thickness: 1,
              color: Colors.black.withValues(alpha: 0.20),
            ),

            // EMAIL ROW
            SizedBox(
              height: 41,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.025,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.mail_outline,
                      size: (width * 0.06).clamp(20.0, 25.0),
                      color: Colors.black,
                    ),

                    SizedBox(width: width * 0.045),

                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('Email us'),
                            style: const TextStyle(
                              fontFamily: 'Geologica',
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                              color: Colors.black,
                            ),
                          ),

                          const Text(
                            'Support@metersay.com',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 8,
                              fontWeight: FontWeight.w300,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIXED FOOTER
  Widget _buildFooter(double height) {
    return Container(
      width: double.infinity,
      height: height,
      color: dark,
    );
  }
}