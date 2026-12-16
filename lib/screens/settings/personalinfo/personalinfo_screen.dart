import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/services/auth_service.dart';
import 'package:metersay_app/widgets/profile_avatar.dart';

class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({super.key});

  @override
  State<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState
    extends State<PersonalInformationScreen> {

  // ==========================================
  // COLORS
  // ==========================================

  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);
  static const Color lightGrey = Color(0xFFD9D9D9);

  // ==========================================
  // RESPONSIVE SETTINGS
  // ==========================================

  static const double desktopMaxWidth = 750;

  // ==========================================
  // FORM CONTROLLERS
  // ==========================================

  final TextEditingController fullNameController =
  TextEditingController();

  final TextEditingController phoneController =
  TextEditingController();

  final TextEditingController dobController =
  TextEditingController();

  final TextEditingController addressController =
  TextEditingController();

  // ==========================================
  // STATE VARIABLES
  // ==========================================

  bool isSaving = false;
  bool _isUploadingPhoto = false;
  String? _profilePhotoUrl;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final local = await AuthService().getCurrentUser();
    if (mounted) {
      setState(() {
        if (local['name'] != null && local['name'].toString().isNotEmpty) {
          fullNameController.text = local['name'];
        }
        if (local['phoneNumber'] != null && local['phoneNumber'].toString().isNotEmpty) {
          phoneController.text = local['phoneNumber'];
        }
        _profilePhotoUrl = local['profilePhotoUrl']?.toString();
      });
    }

    final fresh = await AuthService().fetchProfile();
    if (mounted && fresh['success'] == true && fresh['data'] != null) {
      final data = fresh['data'];
      setState(() {
        if (data['name'] != null) fullNameController.text = data['name'];
        if (data['phoneNumber'] != null) phoneController.text = data['phoneNumber'];
        _profilePhotoUrl = data['profilePhotoUrl']?.toString();
      });
    }
  }

  Future<void> _pickAndUploadPhoto() async {
    if (_isUploadingPhoto) return;
    await ProfilePhotoPickerHelper.pickAndUpload(
      context: context,
      onUploadingChanged: (uploading) {
        if (mounted) setState(() => _isUploadingPhoto = uploading);
      },
      onPhotoUploaded: (url) {
        if (mounted) setState(() => _profilePhotoUrl = url);
      },
    );
  }

  @override
  void dispose() {
    fullNameController.dispose();
    phoneController.dispose();
    dobController.dispose();
    addressController.dispose();

    super.dispose();
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {

    return LayoutBuilder(
      builder: (context, constraints) {

        final double screenWidth = constraints.maxWidth;
        final double screenHeight = constraints.maxHeight;

        final bool isDesktop = screenWidth >= 1024;
        final bool isTablet =
            screenWidth >= 600 && screenWidth < 1024;

        final double contentWidth = isDesktop
            ? desktopMaxWidth
            : screenWidth;

        final double headerHeight = screenWidth < 600
            ? 80
            : 80;

        final double footerHeight = screenWidth < 600
            ? 80
            : 80;

        return Scaffold(
          backgroundColor: Colors.white,
          resizeToAvoidBottomInset: true,

          body: SafeArea(
            bottom: false,

            child: Column(
              children: [

                // ==================================
                // PART 2 - HEADER PLACEHOLDER
                // ==================================


// ==========================================
// PART 2 - RESPONSIVE YELLOW HEADER
// ==========================================

                Container(
                  height: headerHeight,
                  width: double.infinity,
                  color: yellow,

                  child: LayoutBuilder(
                    builder: (context, headerConstraints) {

                      final double width = headerConstraints.maxWidth;

                      final double iconSize =
                      (width * 0.085).clamp(25.0, 36.0);

                      final double titleSize =
                      (width * 0.052).clamp(17.0, 25.0);

                      return Stack(
                        alignment: Alignment.center,

                        children: [

                          // BACK BUTTON
                          Positioned(
                            left: width * 0.025,

                            child: IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },

                              icon: Icon(
                                Icons.arrow_back,
                                color: Colors.black,
                                size: iconSize,
                              ),
                            ),
                          ),

                          // CENTER TITLE
                          Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: width * 0.17,
                              ),

                              child: Text(
                                context.tr('Personal Information'),

                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,

                                textAlign: TextAlign.center,

                                style: TextStyle(
                                  fontFamily: 'Geologica',
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),

                          // NOTIFICATION BELL
                          Positioned(
                            right: width * 0.025,

                            child: IconButton(
                              onPressed: () {
                                // TODO: Connect notification screen later.
                              },

                              icon: Icon(
                                Icons.notifications_none,
                                color: Colors.black,
                                size: iconSize,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),


                // ==================================
                // MAIN SCROLLABLE CONTENT
                // ==================================

                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: contentWidth,
                      ),

                      child: SizedBox(
                        width: double.infinity,

                        child: SingleChildScrollView(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth < 600
                                ? 18
                                : isTablet
                                ? 35
                                : 45,
                            vertical: 15,
                          ),

                          child: Column(
                            children: [

                              // PART 3 - PROFILE PHOTO

                              // ==========================================
                              // PART 3 - PROFILE PHOTO SECTION
                              // ==========================================

                              LayoutBuilder(
                                builder: (context, photoConstraints) {

                                  final double width = photoConstraints.maxWidth;

                                  final double profileSize =
                                  (width * 0.23).clamp(75.0, 105.0);

                                  final double editSize =
                                  (profileSize * 0.38).clamp(27.0, 38.0);

                                  final double textSize =
                                  (width * 0.038).clamp(12.0, 16.0);

                                  return SizedBox(
                                    width: double.infinity,
                                    height: 150,

                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [

                                        // PROFILE PHOTO ICON WITH EDIT SYMBOL

                                        GestureDetector(
                                          onTap: _pickAndUploadPhoto,

                                          child: SizedBox(
                                            width: profileSize,
                                            height: profileSize,

                                            child: Stack(
                                              clipBehavior: Clip.none,
                                              children: [

                                                // PROFILE PHOTO OR DEFAULT ICON

                                                Center(
                                                  child: _isUploadingPhoto
                                                      ? const CircularProgressIndicator(
                                                          strokeWidth: 2.5,
                                                          color: Color(0xFFFFD329),
                                                        )
                                                      : ValueListenableBuilder<String?>(
                                                          valueListenable: AuthService.profilePhotoNotifier,
                                                          builder: (context, notifiedUrl, _) {
                                                            return ProfileAvatar(
                                                              photoUrl: notifiedUrl ?? _profilePhotoUrl,
                                                              width: profileSize,
                                                              height: profileSize,
                                                              placeholder: Center(
                                                                child: Icon(
                                                                  Icons.person_outline,
                                                                  size: profileSize * 0.88,
                                                                  color: Colors.black,
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                ),

                                                // EDIT PENCIL ICON

                                                Positioned(
                                                  right: 0,
                                                  bottom: 0,

                                                  child: Container(
                                                    padding: const EdgeInsets.all(2),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white.withValues(alpha: 0.85),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      Icons.edit_outlined,
                                                      size: editSize,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 8),

                                        // CHANGE PHOTO TEXT

                                        Text(
                                          context.tr('Tap to change profile photo'),

                                          textAlign: TextAlign.center,

                                          style: TextStyle(
                                            fontFamily: 'Geologica',
                                            fontSize: textSize,
                                            fontWeight: FontWeight.w300,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),

                              // PART 4 - FORM FIELDS

                              // ==========================================
                              // PART 4 - PERSONAL INFORMATION FORM
                              // ==========================================

                              LayoutBuilder(
                                builder: (context, formConstraints) {

                                  final double width = formConstraints.maxWidth;

                                  final double iconSize =
                                  (width * 0.105).clamp(27.0, 40.0);

                                  final double labelSize =
                                  (width * 0.034).clamp(11.0, 14.0);

                                  final double fieldHeight =
                                  (width * 0.105).clamp(39.0, 48.0);

                                  final double fieldFontSize =
                                  (width * 0.038).clamp(13.0, 16.0);

                                  // ========================================
                                  // REUSABLE FORM FIELD
                                  // ========================================

                                  Widget buildProfileField({
                                    required String label,
                                    required IconData icon,
                                    required TextEditingController controller,
                                    required double fieldHeight,
                                    TextInputType keyboardType = TextInputType.text,
                                    bool isAddress = false,
                                    bool isDate = false,
                                  }) {

                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 17),

                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,

                                        children: [

                                          // LEFT ICON

                                          SizedBox(
                                            width: 42,

                                            child: Icon(
                                              icon,
                                              size: iconSize,
                                              color: Colors.black,
                                            ),
                                          ),

                                          const SizedBox(width: 8),

                                          // LABEL AND INPUT

                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,

                                              children: [

                                                Text(
                                                  label,

                                                  style: TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: labelSize,
                                                    fontWeight: FontWeight.w400,
                                                    color: Colors.black,
                                                  ),
                                                ),

                                                const SizedBox(height: 2),

                                                SizedBox(
                                                  height: isAddress ? 76 : fieldHeight,

                                                  child: TextFormField(
                                                    controller: controller,

                                                    keyboardType: keyboardType,

                                                    readOnly: isDate,

                                                    maxLines: isAddress ? 3 : 1,

                                                    textAlignVertical: isAddress
                                                        ? TextAlignVertical.top
                                                        : TextAlignVertical.center,

                                                    style: TextStyle(
                                                      fontFamily: 'Inter',
                                                      fontSize: fieldFontSize,
                                                      color: Colors.black,
                                                    ),

                                                    onTap: isDate
                                                        ? () async {

                                                      final DateTime? selectedDate =
                                                      await showDatePicker(
                                                        context: context,
                                                        initialDate: DateTime(2000),
                                                        firstDate: DateTime(1900),
                                                        lastDate: DateTime.now(),
                                                      );

                                                      if (selectedDate != null) {
                                                        setState(() {
                                                          dobController.text =
                                                          '${selectedDate.day.toString().padLeft(2, '0')}/'
                                                              '${selectedDate.month.toString().padLeft(2, '0')}/'
                                                              '${selectedDate.year}';
                                                        });
                                                      }
                                                    }
                                                        : null,

                                                    decoration: InputDecoration(
                                                      contentPadding: EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: isAddress ? 10 : 8,
                                                      ),

                                                      filled: true,
                                                      fillColor: Colors.white,

                                                      border: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(10),
                                                        borderSide: BorderSide(
                                                          color: Colors.black.withValues(alpha: 0.20),
                                                        ),
                                                      ),

                                                      enabledBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(10),
                                                        borderSide: BorderSide(
                                                          color: Colors.black.withValues(alpha: 0.20),
                                                        ),
                                                      ),

                                                      focusedBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(10),
                                                        borderSide: const BorderSide(
                                                          color: Colors.black54,
                                                          width: 1.2,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }

                                  return Column(
                                    children: [

                                      // FULL NAME

                                      buildProfileField(
                                        label: context.tr('Full Name'),
                                        icon: Icons.badge_outlined,
                                        controller: fullNameController,
                                        fieldHeight: fieldHeight,
                                      ),

                                      // PHONE NUMBER

                                      buildProfileField(
                                        label: context.tr('Phone Number'),
                                        icon: Icons.phone_outlined,
                                        controller: phoneController,
                                        fieldHeight: fieldHeight,
                                        keyboardType: TextInputType.phone,
                                      ),

                                      // DATE OF BIRTH

                                      buildProfileField(
                                        label: context.tr('Date Of Birth'),
                                        icon: Icons.calendar_month_outlined,
                                        controller: dobController,
                                        fieldHeight: fieldHeight,
                                        isDate: true,
                                      ),

                                      // HOME ADDRESS

                                      buildProfileField(
                                        label: context.tr('Home Address'),
                                        icon: Icons.location_on,
                                        controller: addressController,
                                        fieldHeight: fieldHeight,
                                        isAddress: true,
                                        keyboardType: TextInputType.streetAddress,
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

                // ==================================
                // PART 5 - SAVE BUTTON PLACEHOLDER
                // ==================================


                // ==========================================
                // PART 5 - RESPONSIVE SAVE BUTTON
                // ==========================================

                LayoutBuilder(
                  builder: (context, saveConstraints) {

                    final double width = saveConstraints.maxWidth;

                    final double buttonWidth =
                    (width * 0.53).clamp(180.0, 300.0);

                    final double buttonHeight =
                    (width * 0.115).clamp(45.0, 54.0);

                    final double textSize =
                    (width * 0.036).clamp(13.0, 16.0);

                    return Container(
                      width: double.infinity,
                      color: Colors.white,

                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                      ),

                      child: Center(
                        child: SizedBox(
                          width: buttonWidth,
                          height: buttonHeight,

                          child: ElevatedButton(
                            onPressed: isSaving
                                ? null
                                : () {

                              // TODO:
                              // Validate form fields.
                              // Connect Save Profile API.
                              // Send profile details to backend.

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    context.tr('Profile save API will be connected later.'),
                                  ),
                                ),
                              );
                            },

                            style: ElevatedButton.styleFrom(
                              backgroundColor: lightGrey,
                              foregroundColor: Colors.black,
                              disabledBackgroundColor: lightGrey,

                              elevation: 0,

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),

                            child: Text(
                              context.tr('Save'),

                              style: TextStyle(
                                fontFamily: 'Geologica',
                                fontSize: textSize,
                                fontWeight: FontWeight.w400,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),


                // ==================================
                // FIXED DARK FOOTER
                // ==================================

                Container(
                  width: double.infinity,
                  height: footerHeight,
                  color: dark,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}