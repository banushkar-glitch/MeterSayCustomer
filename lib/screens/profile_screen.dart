import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/screens/settings/help_support/helpsupportsetting_screen.dart';
import 'package:metersay_app/screens/settings/language_setting/languagesetting_screen.dart';
import 'package:metersay_app/screens/settings/logout/logoutsetting_screen.dart';
import 'package:metersay_app/screens/settings/personalinfo/personalinfo_screen.dart';
import 'package:metersay_app/screens/settings/terms%20condition/termscondition_screen.dart';
import 'package:metersay_app/widgets/profile_avatar.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _customerName = "Customer";
  String _customerPhone = "+91XXXXXXXXXX";
  String _customerEmail = "";
  String? _profilePhotoUrl;
  bool _isUploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    // First load from local storage
    final localData = await AuthService().getCurrentUser();
    if (mounted && localData['name'] != null && localData['name'].toString().isNotEmpty) {
      setState(() {
        _customerName = localData['name'];
        _customerPhone = localData['phoneNumber'];
        _customerEmail = localData['email'] ?? "";
        _profilePhotoUrl = localData['profilePhotoUrl']?.toString();
      });
    }

    // Then attempt fetching fresh profile from backend
    final result = await AuthService().fetchProfile();
    if (mounted && result['success'] == true && result['data'] != null) {
      setState(() {
        _customerName = result['data']['name'] ?? _customerName;
        _customerPhone = result['data']['phoneNumber'] ?? _customerPhone;
        _customerEmail = result['data']['email'] ?? _customerEmail;
        _profilePhotoUrl = result['data']['profilePhotoUrl']?.toString();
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

  void _handleLogout() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LogoutScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3C65A),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [

              // 🔝 TOP BAR
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Navigator.canPop(context) ? Icons.arrow_back : Icons.menu,
                        size: 28,
                      ),
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                    ),
                    Text(
                      context.tr("My Profile"),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const Icon(Icons.notifications_none, size: 28),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 👤 PROFILE IMAGE
              GestureDetector(
                onTap: _pickAndUploadPhoto,
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.white,
                  child: _isUploadingPhoto
                      ? const CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.blue,
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : ValueListenableBuilder<String?>(
                          valueListenable: AuthService.profilePhotoNotifier,
                          builder: (context, notifiedUrl, _) {
                            return ProfileAvatar(
                              photoUrl: notifiedUrl ?? _profilePhotoUrl,
                              width: 70,
                              height: 70,
                              backgroundColor: Colors.blue,
                              placeholder: const CircleAvatar(
                                radius: 35,
                                backgroundColor: Colors.blue,
                                child: Icon(Icons.person, size: 40, color: Colors.white),
                              ),
                            );
                          },
                        ),
                ),
              ),

              const SizedBox(height: 15),

              // 👤 NAME (Backend connected)
              Text(
                _customerName,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              // ⭐ RATING
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, color: Colors.amber),
                  const SizedBox(width: 5),
                  Text(context.tr("Rating"), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),

              const SizedBox(height: 25),

              // 📄 DETAILS CARD
              _buildInfoCard(),

              const SizedBox(height: 20),

              // ⚙️ SETTINGS CARD
              _buildSettingsCard(context),

              const SizedBox(height: 25),

              // 🔴 LOGOUT BUTTON
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: _handleLogout,
                    child: Text(
                      context.tr("Logout"),
                      style: const TextStyle(color: Colors.red, fontSize: 18),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // 📄 INFO CARD
  Widget _buildInfoCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [

            _infoRow(
              Icons.email_outlined,
              context.tr("Email"),
              _customerEmail,
            ),
            const Divider(),

            _infoRow(
              Icons.person,
              context.tr("Name"),
              _customerName,
            ),
            const Divider(),

            _infoRow(Icons.phone, context.tr("Phone"), _customerPhone),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 16)),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // ⚙️ SETTINGS CARD
  Widget _buildSettingsCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [

            _settingItem(
              context,
              Icons.person_outline,
              context.tr("Edit Profile"),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PersonalInformationScreen()),
                );
                _loadProfile();
              },
            ),

            const Divider(),

            _settingItem(
              context,
              Icons.language,
              context.tr("Language"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LanguageScreen()),
                );
              },
            ),

            const Divider(),

            _settingItem(
              context,
              Icons.help_outline,
              context.tr("Help"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HelpSupportScreen()),
                );
              },
            ),

            const Divider(),

            _settingItem(
              context,
              Icons.description_outlined,
              context.tr("Terms & Conditions"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TermsConditionsScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingItem(
      BuildContext context,
      IconData icon,
      String title, {
        required VoidCallback onTap,
      }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title, style: const TextStyle(fontSize: 16)),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}