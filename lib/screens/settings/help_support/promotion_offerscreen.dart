import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';

class PromotionsOffersHelpScreen extends StatefulWidget {
  const PromotionsOffersHelpScreen({super.key});

  @override
  State<PromotionsOffersHelpScreen> createState() =>
      _PromotionsOffersHelpScreenState();
}

class _PromotionsOffersHelpScreenState
    extends State<PromotionsOffersHelpScreen> {
  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);
  static const Color dividerColor = Color(0xFFD9D9D9);

  final TextEditingController searchController =
  TextEditingController();

  final List<Map<String, String>> issues = [
    {
      'title': 'Promo Code Not Working',
      'description': 'Facing issues while applying promo code?',
    },
    {
      'title': 'Offer Not Received',
      'description': "Didn't receive the offer or bonus?",
    },
    {
      'title': 'Offer Validity & Expiry',
      'description': 'Check offer validity and expiry related issues',
    },
    {
      'title': 'Missed Bonus or Incentive',
      'description': "Didn't receive your expected bonus or incentive?",
    },
    {
      'title': 'Incorrect Bonus Amount',
      'description': 'Received lower bonus than expected?',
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
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;

          final headerHeight =
          (height * 0.116).clamp(76.0, 110.0);
          final footerHeight =
          (height * 0.116).clamp(76.0, 110.0);

          final filteredIssues = issues.where((issue) {
            final query = searchController.text.toLowerCase();
            final rawTitle = issue['title']!.toLowerCase();
            final rawDescription = issue['description']!.toLowerCase();
            final trTitle = context.tr(issue['title']!).toLowerCase();
            final trDescription = context.tr(issue['description']!).toLowerCase();

            return rawTitle.contains(query) ||
                rawDescription.contains(query) ||
                trTitle.contains(query) ||
                trDescription.contains(query);
          }).toList();

          return Column(
            children: [
              // FIXED HEADER
              Container(
                height: headerHeight,
                width: double.infinity,
                color: yellow,
                child: SafeArea(
                  bottom: false,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.black,
                            size: 32,
                          ),
                        ),
                      ),
                      Text(
                        context.tr('Promotions & Offers'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Geologica',
                          fontSize: (width * 0.051).clamp(17.0, 22.0),
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          onPressed: () {
                            // Connect notification screen here.
                          },
                          icon: const Icon(
                            Icons.notifications_none,
                            color: Colors.black,
                            size: 34,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // SCROLLABLE MIDDLE CONTENT
              Expanded(
                child: ScrollConfiguration(
                  behavior: const MaterialScrollBehavior().copyWith(
                    scrollbars: false,
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 700,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: (width * 0.05).clamp(18.0, 35.0),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: (width * 0.071).clamp(22.0, 32.0),
                              ),

                              // HEADING
                              Center(
                                child: Text(
                                  context.tr('Have questions about offers?'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Geologica',
                                    fontSize:
                                    (width * 0.051).clamp(17.0, 22.0),
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              // DESCRIPTION
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal:
                                  (width * 0.045).clamp(15.0, 30.0),
                                ),
                                child: Text(
                                  context.tr('Find answers to all your questions related to promotions and offers.'),
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize:
                                    (width * 0.031).clamp(10.0, 14.0),
                                    fontWeight: FontWeight.w400,
                                    height: 1.25,
                                    color: Colors.black,
                                  ),
                                ),
                              ),

                              SizedBox(
                                height: (width * 0.061).clamp(20.0, 30.0),
                              ),

                              // SEARCH BAR
                              Container(
                                height:
                                (width * 0.099).clamp(38.0, 46.0),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.black.withValues(
                                      alpha: 0.20,
                                    ),
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(width: width * 0.035),
                                    const Icon(
                                      Icons.search,
                                      size: 23,
                                      color: Colors.black,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextField(
                                        controller: searchController,
                                        textAlign: TextAlign.center,
                                        textAlignVertical:
                                        TextAlignVertical.center,
                                        onChanged: (_) => setState(() {}),
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12,
                                        ),
                                        decoration: InputDecoration(
                                          hintText:
                                          context.tr('Search promotions and offers issues'),
                                          hintStyle: const TextStyle(
                                            fontFamily: 'Geologica',
                                            fontSize: 11,
                                            fontWeight: FontWeight.w300,
                                          ),
                                          border: InputBorder.none,
                                          isDense: true,
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                ),
                              ),

                              SizedBox(
                                height: (width * 0.061).clamp(20.0, 28.0),
                              ),

                              // SECTION TITLE
                              Text(
                                context.tr('Common Promotions & Offers Issues'),
                                style: TextStyle(
                                  fontFamily: 'Geologica',
                                  fontSize:
                                  (width * 0.033).clamp(12.0, 15.0),
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                              ),

                              const SizedBox(height: 12),

                              // PROMOTIONS ISSUE LIST
                              ...filteredIssues.map((issue) {
                                return Column(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        // Open selected issue details here.
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal:
                                          (width * 0.05).clamp(15.0, 22.0),
                                          vertical:
                                          (width * 0.035).clamp(12.0, 17.0),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    context.tr(issue['title']!),
                                                    style: TextStyle(
                                                      fontFamily: 'Inter',
                                                      fontSize: (width * 0.031)
                                                          .clamp(11.0, 14.0),
                                                      fontWeight: FontWeight.w700,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    context.tr(issue['description']!),
                                                    style: TextStyle(
                                                      fontFamily: 'Inter',
                                                      fontSize: (width * 0.031)
                                                          .clamp(11.0, 14.0),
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
                                              size: 21,
                                              color: Colors.black,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: dividerColor,
                                    ),
                                  ],
                                );
                              }),

                              const SizedBox(height: 15),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // FIXED CHAT AND EMAIL SUPPORT BOX
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Container(
                    margin: EdgeInsets.fromLTRB(
                      (width * 0.074).clamp(20.0, 35.0),
                      8,
                      (width * 0.06).clamp(18.0, 35.0),
                      12,
                    ),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.20),
                      ),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 9,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.headset_mic_outlined,
                                size: 25,
                                color: Colors.black,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  context.tr('Still need help?'),
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  // Connect chat support here.
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                  const Color(0xFF4C4545),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  minimumSize: Size.zero,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 25,
                                    vertical: 6,
                                  ),
                                  tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                child: Text(
                                  context.tr('Chat with Us'),
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 9,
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
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.mail_outline,
                                size: 23,
                                color: Colors.black,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.tr('Email us'),
                                      style: const TextStyle(
                                        fontFamily: 'Geologica',
                                        fontSize: 10,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const Text(
                                      'Support@metersay.com',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 8,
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
              ),

              // FIXED FOOTER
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