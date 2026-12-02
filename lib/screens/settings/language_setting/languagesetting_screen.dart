import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/services/auth_service.dart';
import 'package:metersay_app/services/locale_service.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  static const Color yellow = Color(0xFFFFD329);
  static const Color footerColor = Color(0xFF3C3A3A);
  static const Color cardColor = Color(0xFFD9D9D9);
  static const Color buttonColor = Color(0xFF4C4545);
  static const Color checkboxColor = Color(0xFF625B71);

  static const double maxContentWidth = 600;

  bool _isSaving = false;

  final List<Map<String, dynamic>> languages = [
    {'code': 'en', 'name': 'English', 'nativeName': 'English', 'selected': true},
    {'code': 'mr', 'name': 'Marathi', 'nativeName': 'मराठी', 'selected': false},
    {'code': 'hi', 'name': 'Hindi', 'nativeName': 'हिंदी', 'selected': false},
  ];

  @override
  void initState() {
    super.initState();
    _syncSelectedLanguage(LocaleService.instance.currentLanguageCode);
  }

  void _syncSelectedLanguage(String code) {
    final normalized = LocaleService.normalizeCode(code);
    for (final lang in languages) {
      lang['selected'] = (lang['code'] == normalized);
    }
  }

  void toggleLanguage(int index) {
    setState(() {
      for (int i = 0; i < languages.length; i++) {
        languages[i]['selected'] = (i == index);
      }
    });
    final selectedCode = languages[index]['code'] as String;
    LocaleService.instance.setLocale(selectedCode);
  }

  Future<void> saveLanguages() async {
    final selectedLanguage = languages.firstWhere(
      (language) => language['selected'] == true,
      orElse: () => <String, dynamic>{},
    );

    if (selectedLanguage.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Please select a language.')),
        ),
      );
      return;
    }

    final String code = selectedLanguage['code'] as String;
    final String nativeName = selectedLanguage['nativeName'] as String;

    setState(() => _isSaving = true);
    final result = await AuthService().updatePreferredLanguage(code);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Language updated to {lang}', params: {'lang': nativeName}),
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, code);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? context.tr('Language updated to {lang}', params: {'lang': nativeName}),
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final screenHeight = constraints.maxHeight;

          final headerHeight =
          (screenHeight * 0.116).clamp(76.0, 99.0);

          final footerHeight =
          (screenHeight * 0.116).clamp(76.0, 99.0);

          final contentWidth = screenWidth > maxContentWidth
              ? maxContentWidth
              : screenWidth;

          return Column(
            children: [
              // FIXED HEADER
              _buildHeader(screenWidth, headerHeight),

              // SCROLLABLE MIDDLE CONTENT
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: contentWidth,
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context).copyWith(
                        scrollbars: false,
                      ),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: _buildMainContent(
                          contentWidth,
                          screenHeight,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // FIXED FOOTER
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
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.arrow_back,
                size: 32,
                color: Colors.black,
              ),
            ),
          ),
          Text(
            context.tr('Language'),
            style: const TextStyle(
              fontFamily: 'Geologica',
              fontSize: 20,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),
          Positioned(
            right: width * 0.055,
            child: const Icon(
              Icons.notifications_none,
              size: 34,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // COMPACT MIDDLE CONTENT
  Widget _buildMainContent(double width, double screenHeight) {
    final scale = (screenHeight / 852).clamp(0.75, 1.0);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.048,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 15 * scale),

          // TRANSLATION ICON
          Icon(
            Icons.translate,
            size: 48 * scale,
            color: Colors.black,
          ),

          SizedBox(height: 10 * scale),

          // HEADING
          Text(
            context.tr('Select your preferred language'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Geologica',
              fontSize: 18 * scale,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),

          SizedBox(height: 25 * scale),

          // LANGUAGE CARDS
          ...List.generate(
            languages.length,
                (index) => Padding(
              padding: EdgeInsets.only(
                bottom: 22 * scale,
              ),
              child: _buildLanguageCard(index, scale),
            ),
          ),

          SizedBox(height: 65 * scale),

          // SAVE BUTTON
          SizedBox(
            width: double.infinity,
            height: 48 * scale,
            child: ElevatedButton(
              onPressed: _isSaving ? null : saveLanguages,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      context.tr('Save & Continue'),
                      style: TextStyle(
                        fontFamily: 'Geologica',
                        fontSize: 20 * scale,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),

          SizedBox(height: 15 * scale),
        ],
      ),
    );
  }

  // COMPACT LANGUAGE CARD
  Widget _buildLanguageCard(int index, double scale) {
    final language = languages[index];
    final isSelected = language['selected'] as bool;

    return InkWell(
      onTap: () => toggleLanguage(index),
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: double.infinity,
        height: 65 * scale,
        padding: EdgeInsets.symmetric(
          horizontal: 26 * scale,
        ),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    language['nativeName'] as String,
                    style: TextStyle(
                      fontFamily: 'Geologica',
                      fontSize: 21 * scale,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    language['name'] as String,
                    style: TextStyle(
                      fontFamily: 'Geologica',
                      fontSize: 10 * scale,
                      fontWeight: FontWeight.w300,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            Transform.scale(
              scale: 0.85 * scale,
              child: Checkbox(
                value: isSelected,
                onChanged: (_) => toggleLanguage(index),
                activeColor: checkboxColor,
                checkColor: Colors.white,
                side: const BorderSide(
                  color: checkboxColor,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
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
      color: footerColor,
    );
  }
}