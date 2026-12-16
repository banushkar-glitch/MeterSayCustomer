import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/screens/profile_screen.dart';
import 'package:metersay_app/screens/settings/logout/logoutsetting_screen.dart';
import 'package:metersay_app/screens/settings/settings_screen.dart';
import 'package:metersay_app/services/auth_service.dart';
import 'package:metersay_app/sliders/mytrips_screen.dart';
import 'package:metersay_app/sliders/slidebar_screen.dart';
import 'package:metersay_app/widgets/profile_avatar.dart';

class CustomerMenuScreen extends StatefulWidget {
  final VoidCallback? onClose;

  const CustomerMenuScreen({
    super.key,
    this.onClose,
  });

  @override
  State<CustomerMenuScreen> createState() => _CustomerMenuScreenState();
}

class _CustomerMenuScreenState extends State<CustomerMenuScreen> {
  String _customerName = "Customer Name";
  String _customerContact = "customer@email.com";
  String? _profilePhotoUrl;

  @override
  void initState() {
    super.initState();
    _loadCustomerInfo();
  }

  Future<void> _loadCustomerInfo() async {
    final local = await AuthService().getCurrentUser();
    if (mounted) {
      setState(() {
        if (local['name'] != null && local['name'].toString().isNotEmpty) {
          _customerName = local['name'];
        }
        if (local['phoneNumber'] != null && local['phoneNumber'].toString().isNotEmpty) {
          _customerContact = local['phoneNumber'];
        }
        _profilePhotoUrl = local['profilePhotoUrl']?.toString();
      });
    }

    final fresh = await AuthService().fetchProfile();
    if (mounted && fresh['success'] == true && fresh['data'] != null) {
      final data = fresh['data'];
      setState(() {
        if (data['name'] != null && data['name'].toString().isNotEmpty) {
          _customerName = data['name'];
        }
        if (data['phoneNumber'] != null && data['phoneNumber'].toString().isNotEmpty) {
          _customerContact = data['phoneNumber'];
        }
        _profilePhotoUrl = data['profilePhotoUrl']?.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    final double screenWidth = size.width;

    final bool isDesktop = screenWidth >= 900;
    final bool isTablet =
        screenWidth >= 600 && screenWidth < 900;

    // =====================================================
    // RESPONSIVE DRAWER WIDTH
    // =====================================================

    final double drawerWidth = isDesktop
        ? 360
        : isTablet
        ? screenWidth * 0.60
        : screenWidth * 0.68;

    return Scaffold(
      backgroundColor: Colors.transparent,

      body: Stack(
        children: [

          // =================================================
          // DARK OVERLAY
          // =================================================

          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                widget.onClose?.call();
              },
              child: Container(
                color: Colors.black.withOpacity(0.55),
              ),
            ),
          ),
          // =================================================
          // LEFT SLIDER
          // =================================================

          Positioned(
            top: MediaQuery.of(context).padding.top,
            left: 0,
            bottom: 0,

            child: GestureDetector(
              onHorizontalDragEnd: (details) {
                // Right to left swipe
                if (details.primaryVelocity != null &&
                    details.primaryVelocity! < -300) {
                  widget.onClose?.call();
                }
              },

              child: SizedBox(
                width: drawerWidth,

                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F3FA),

                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(
                        isDesktop
                            ? 24
                            : isTablet
                            ? 20
                            : 18,
                      ),

                      bottomRight: Radius.circular(
                        isDesktop
                            ? 24
                            : isTablet
                            ? 20
                            : 18,
                      ),
                    ),
                  ),

                  child: Column(
                    children: [

                      // =================================================
                      // PROFILE HEADER - SMALL RESPONSIVE
                      // =================================================

                      Container(
                        width: double.infinity,

                        padding: EdgeInsets.only(
                          top: isDesktop
                              ? 36
                              : isTablet
                              ? 33
                              : 30,

                          left: isDesktop
                              ? 28
                              : isTablet
                              ? 24
                              : 21,

                          right: isDesktop
                              ? 18
                              : isTablet
                              ? 15
                              : 13,

                          bottom: isDesktop
                              ? 18
                              : isTablet
                              ? 13
                              : 15,
                        ),

                        decoration: const BoxDecoration(
                          color: Color(0xFFE8CC58),
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [

                            // =========================================
                            // PROFILE ICON / PHOTO
                            // =========================================

                            Builder(
                              builder: (context) {
                                final double avatarSize = isDesktop
                                    ? 90
                                    : isTablet
                                    ? 80
                                    : 70;
                                return ValueListenableBuilder<String?>(
                                  valueListenable: AuthService.profilePhotoNotifier,
                                  builder: (context, notifiedUrl, _) {
                                    return ProfileAvatar(
                                      photoUrl: notifiedUrl ?? _profilePhotoUrl,
                                      width: avatarSize,
                                      height: avatarSize,
                                      backgroundColor: const Color(0xFFE9DDF9),
                                      placeholder: Container(
                                        width: avatarSize,
                                        height: avatarSize,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Color(0xFFE9DDF9),
                                        ),
                                        child: Icon(
                                          Icons.person,
                                          color: const Color(0xFF51348D),
                                          size: isDesktop
                                              ? 45
                                              : isTablet
                                              ? 40
                                              : 35,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),

                            SizedBox(
                              height: isDesktop
                                  ? 20
                                  : isTablet
                                  ? 14
                                  : 18,
                            ),

                            // =========================================
                            // CUSTOMER NAME
                            // =========================================

                            Text(
                              _customerName == "Customer Name"
                                  ? context.tr("Customer Name")
                                  : _customerName,

                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,

                              style: TextStyle(
                                fontSize: isDesktop
                                    ? 24
                                    : isTablet
                                    ? 21
                                    : 21,

                                fontWeight: FontWeight.w400,

                                color: Colors.white,
                              ),
                            ),

                            SizedBox(
                              height: isDesktop
                                  ? 10
                                  : isTablet
                                  ? 7
                                  : 8,
                            ),

                            // =========================================
                            // CONTACT / EMAIL
                            // =========================================

                            Text(
                              _customerContact,

                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,

                              style: TextStyle(
                                fontSize: isDesktop
                                    ? 24
                                    : isTablet
                                    ? 21
                                    : 21,

                                fontWeight: FontWeight.w400,

                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // =================================================
                      // MENU ITEMS
                      // =================================================

                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [

                              // =========================================
                              // MY PROFILE
                              // =========================================

                              _buildMenuItem(
                                icon: Icons.person,
                                title: 'My Profile',
                                isDesktop: isDesktop,
                                isTablet: isTablet,
                                onTap: () {
                                  widget.onClose?.call();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const ProfileScreen(),
                                    ),
                                  );
                                },
                              ),

                              // =========================================
                              // MY TRIPS
                              // =========================================

                              _buildMenuItem(
                                icon: Icons.history,
                                title: 'My Trips',
                                isDesktop: isDesktop,
                                isTablet: isTablet,
                                onTap: () {
                                  widget.onClose?.call();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const RideHistoryScreen(),
                                    ),
                                  );
                                },
                              ),

                              // =========================================
                              // CUSTOMER DASHBOARD
                              // =========================================

                              _buildMenuItem(
                                icon: Icons.dashboard,
                                title: 'Customer Dashboard',
                                isDesktop: isDesktop,
                                isTablet: isTablet,
                                onTap: () {
                                  widget.onClose?.call();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const CustomerDashboardScreen(),
                                    ),
                                  );
                                },
                              ),

                              // =========================================
                              // SETTINGS
                              // =========================================

                              _buildMenuItem(
                                icon: Icons.settings,
                                title: 'Settings',
                                isDesktop: isDesktop,
                                isTablet: isTablet,
                                onTap: () {
                                  widget.onClose?.call();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const SettingsScreen(),
                                    ),
                                  );
                                },
                              ),

                              // =========================================
                              // LOGOUT
                              // =========================================

                              _buildMenuItem(
                                icon: Icons.logout,
                                title: 'Logout',
                                isDesktop: isDesktop,
                                isTablet: isTablet,
                                onTap: () {
                                  widget.onClose?.call();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const LogoutScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required bool isDesktop,
    required bool isTablet,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop
              ? 28
              : isTablet
              ? 24
              : 21,

          vertical: isDesktop
              ? 20
              : isTablet
              ? 18
              : 15,
        ),

        child: Row(
          children: [
            Icon(
              icon,

              size: isDesktop
                  ? 30
                  : isTablet
                  ? 27
                  : 24,

              color: const Color(0xFF51348D),
            ),

            SizedBox(
              width: isDesktop
                  ? 20
                  : isTablet
                  ? 18
                  : 15,
            ),

            Expanded(
              child: Text(
                context.tr(title),

                style: TextStyle(
                  fontSize: isDesktop
                      ? 18
                      : isTablet
                      ? 16
                      : 15,

                  fontWeight: FontWeight.w400,

                  color: const Color(0xFF2C2C2C),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
