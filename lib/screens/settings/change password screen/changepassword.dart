import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/services/auth_service.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);

  // Password controllers - ready for future API integration
  final TextEditingController currentPasswordController =
  TextEditingController();

  final TextEditingController newPasswordController =
  TextEditingController();

  final TextEditingController confirmPasswordController =
  TextEditingController();

  // Password visibility
  bool hideCurrentPassword = true;
  bool hideNewPassword = true;
  bool hideConfirmPassword = true;
  bool _isUpdating = false;

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double screenWidth = constraints.maxWidth;

        final bool isDesktop = screenWidth >= 1024;

        final double headerHeight = isDesktop ? 80 : 80;
        final double footerHeight = isDesktop ? 80 : 80;

        final double iconSize = isDesktop ? 42 : 34;

        final double backButtonSize = isDesktop ? 58 : 46;
        final double backArrowSize = isDesktop ? 40 : 34;

        return Scaffold(
          backgroundColor: Colors.white,
          resizeToAvoidBottomInset: true,

          body: Column(
            children: [

              // =====================================
              // PART 1A - FIXED HEADER
              // =====================================

              Container(
                height: headerHeight,
                width: double.infinity,
                color: yellow,

                child: Row(
                  children: [

                    SizedBox(
                      width: screenWidth * 0.15,
                      child: Center(
                        child: IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: Icon(
                            Icons.arrow_back,
                            size: backArrowSize,
                            color: Colors.black,
                          ),
                          constraints: BoxConstraints(
                            minWidth: backButtonSize,
                            minHeight: backButtonSize,
                          ),
                        ),
                      ),
                    ),

                    Expanded(
                      child: Center(
                        child: Text(
                          context.tr('Change Password'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Geologica',
                            fontSize: isDesktop ? 24 : 20,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(
                      width: screenWidth * 0.15,
                      child: Center(
                        child: Icon(
                          Icons.notifications_none,
                          size: iconSize,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // =====================================
              // PART 1B - BODY CONTENT PLACEHOLDER
              // PART 2 WILL BE ADDED HERE
              // =====================================


              Expanded(
                child: LayoutBuilder(
                  builder: (context, bodyConstraints) {

                    final double width = bodyConstraints.maxWidth;
                    final double height = bodyConstraints.maxHeight;

                    final bool isDesktop = width >= 1024;

                    final double contentWidth = isDesktop
                        ? 520
                        : width >= 600
                        ? 480
                        : width * 0.90;

                    final double lockSize = isDesktop ? 100 : 88;

                    final double headingSize = isDesktop ? 25 : 20;

                    return SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),

                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: height,
                        ),

                        child: Center(
                          child: SizedBox(
                            width: contentWidth,

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,

                              children: [

                                // =================================
                                // PART 2A - LOCK ICON
                                // =================================

                                SizedBox(
                                  height: height * 0.025,
                                ),

                                Icon(
                                  Icons.lock_reset,
                                  size: lockSize,
                                  color: Colors.black,
                                ),

                                // =================================
                                // PART 2B - HEADING
                                // =================================

                                SizedBox(
                                  height: height * 0.018,
                                ),

                                Text(
                                  context.tr('Change Your Password'),

                                  textAlign: TextAlign.center,

                                  style: TextStyle(
                                    fontFamily: 'Geologica',
                                    fontSize: headingSize,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),

                                // =================================
                                // PART 3 WILL BE ADDED BELOW
                                // =================================

// =============================================
// PART 3 - PASSWORD INPUT FIELDS
// =============================================

                                SizedBox(height: height * 0.045),

// CURRENT PASSWORD LABEL
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    context.tr('Current Password'),
                                    style: TextStyle(
                                      fontFamily: 'Geologica',
                                      fontSize: isDesktop ? 15 : 13,
                                      fontWeight: FontWeight.w300,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 8),

// CURRENT PASSWORD FIELD
                                SizedBox(
                                  height: isDesktop ? 58 : 52,
                                  child: TextField(
                                    controller: currentPasswordController,
                                    obscureText: hideCurrentPassword,
                                    style: const TextStyle(
                                      fontFamily: 'Geologica',
                                      fontSize: 13,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: context.tr('Enter current password'),
                                      hintStyle: const TextStyle(
                                        fontFamily: 'Geologica',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w200,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 14,
                                      ),
                                      suffixIcon: IconButton(
                                        onPressed: () async {
                                          setState(() {
                                            hideCurrentPassword = !hideCurrentPassword;
                                          });
                                        },
                                        icon: Icon(
                                          hideCurrentPassword
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: Colors.black,
                                          size: 25,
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
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 14),

// NEW PASSWORD LABEL
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    context.tr('New Password'),
                                    style: TextStyle(
                                      fontFamily: 'Geologica',
                                      fontSize: isDesktop ? 15 : 13,
                                      fontWeight: FontWeight.w300,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 8),

// NEW PASSWORD FIELD
                                SizedBox(
                                  height: isDesktop ? 58 : 52,
                                  child: TextField(
                                    controller: newPasswordController,
                                    obscureText: hideNewPassword,
                                    style: const TextStyle(
                                      fontFamily: 'Geologica',
                                      fontSize: 13,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: context.tr('Enter new password'),
                                      hintStyle: const TextStyle(
                                        fontFamily: 'Geologica',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w200,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 14,
                                      ),
                                      suffixIcon: IconButton(
                                        onPressed: () async {
                                          setState(() {
                                            hideNewPassword = !hideNewPassword;
                                          });
                                        },
                                        icon: Icon(
                                          hideNewPassword
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: Colors.black,
                                          size: 25,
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
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 14),

// CONFIRM PASSWORD LABEL
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    context.tr('Confirm Password'),
                                    style: TextStyle(
                                      fontFamily: 'Geologica',
                                      fontSize: isDesktop ? 15 : 13,
                                      fontWeight: FontWeight.w300,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 8),

// CONFIRM PASSWORD FIELD
                                SizedBox(
                                  height: isDesktop ? 58 : 52,
                                  child: TextField(
                                    controller: confirmPasswordController,
                                    obscureText: hideConfirmPassword,
                                    style: const TextStyle(
                                      fontFamily: 'Geologica',
                                      fontSize: 13,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: context.tr('Confirm new password'),
                                      hintStyle: const TextStyle(
                                        fontFamily: 'Geologica',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w200,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 14,
                                      ),
                                      suffixIcon: IconButton(
                                        onPressed: () async {
                                          setState(() {
                                            hideConfirmPassword = !hideConfirmPassword;
                                          });
                                        },
                                        icon: Icon(
                                          hideConfirmPassword
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: Colors.black,
                                          size: 25,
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
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

// =============================================
// PART 4 - PASSWORD REQUIREMENTS BOX
// =============================================

                                SizedBox(
                                  height: height * 0.018,
                                ),

                                Container(
                                  width: double.infinity,

                                  padding: EdgeInsets.symmetric(
                                    horizontal: isDesktop ? 18 : 12,
                                    vertical: isDesktop ? 14 : 9,
                                  ),

                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFFFE6),
                                    border: Border.all(
                                      color: Colors.black.withValues(alpha: 0.20),
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),

                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,

                                    children: [

                                      Text(
                                        context.tr('Password must contain:'),

                                        style: TextStyle(
                                          fontFamily: 'Geologica',
                                          fontSize: isDesktop ? 15 : 13,
                                          fontWeight: FontWeight.w400,
                                          color: Colors.black,
                                        ),
                                      ),

                                      const SizedBox(height: 6),

                                      // REQUIREMENT 1
                                      _passwordRequirement(
                                        context.tr('At least 8 characters'),
                                      ),

                                      // REQUIREMENT 2
                                      _passwordRequirement(
                                        context.tr('One uppercase letter'),
                                      ),

                                      // REQUIREMENT 3
                                      _passwordRequirement(
                                        context.tr('One lowercase letter'),
                                      ),

                                      // REQUIREMENT 4
                                      _passwordRequirement(
                                        context.tr('One number or special character'),
                                      ),
                                    ],
                                  ),
                                ),

// =============================================
// END OF PART 4
// =============================================


// =============================================
// PART 5 - UPDATE PASSWORD BUTTON
// =============================================

                                SizedBox(
                                  height: height * 0.045,
                                ),

                                SizedBox(
                                  width: isDesktop ? 260 : 209,
                                  height: isDesktop ? 54 : 45,

                                  child: ElevatedButton(
                                    onPressed: () async {

                                      // Check empty fields
                                      if (currentPasswordController.text.isEmpty ||
                                          newPasswordController.text.isEmpty ||
                                          confirmPasswordController.text.isEmpty) {

                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(context.tr('Please fill in all password fields')),
                                          ),
                                        );

                                        return;
                                      }

                                      // Check minimum password length
                                      if (newPasswordController.text.length < 8) {

                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(context.tr('Password must contain at least 8 characters')),
                                          ),
                                        );

                                        return;
                                      }

                                      // Check password matching
                                      if (newPasswordController.text !=
                                          confirmPasswordController.text) {

                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(context.tr('New password and confirm password do not match')),
                                          ),
                                        );

                                        return;
                                      }

                                      // =====================================
                                      // BACKEND API INTEGRATION
                                      // =====================================

                                      setState(() => _isUpdating = true);
                                      final result = await AuthService().changePassword(
                                        currentPassword: currentPasswordController.text,
                                        newPassword: newPasswordController.text,
                                      );
                                      if (!mounted) return;
                                      setState(() => _isUpdating = false);

                                      if (result['success'] == true) {
                                        ScaffoldMessenger.of(this.context).showSnackBar(
                                          SnackBar(
                                            content: Text(this.context.tr('Password updated successfully!')),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                        Navigator.pop(this.context);
                                      } else {
                                        ScaffoldMessenger.of(this.context).showSnackBar(
                                          SnackBar(
                                            content: Text(result['message'] ?? this.context.tr('Failed to update password')),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    },

                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFD9D9D9),
                                      foregroundColor: Colors.black,
                                      elevation: 0,

                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                    ),

                                    child: _isUpdating
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.black,
                                            ),
                                          )
                                        : Text(
                                            context.tr('Update Password'),

                                            style: TextStyle(
                                              fontFamily: 'Geologica',
                                              fontSize: isDesktop ? 16 : 14,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.black,
                                            ),
                                          ),
                                  ),
                                ),

                                const SizedBox(height: 20),

// =============================================
// END OF PART 5
// =============================================

                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),


              // =====================================
              // PART 1C - FIXED FOOTER
              // =====================================

              Container(
                height: footerHeight,
                width: double.infinity,
                color: dark,
              ),
            ],
          ),
        );
      },
    );
  }

  // =============================================
  // PASSWORD REQUIREMENT ROW
  // =============================================

  Widget _passwordRequirement(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),

      child: Row(
        children: [

          const Icon(
            Icons.check_circle,
            size: 16,
            color: Color(0xFF555555),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Geologica',
                fontSize: 13,
                fontWeight: FontWeight.w200,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

}