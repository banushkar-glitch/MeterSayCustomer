import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/services/api_config.dart';
import 'package:metersay_app/services/auth_service.dart';

/// Displays a network profile photo with loading state, error fallback, and default placeholder.
class ProfileAvatar extends StatelessWidget {
  final String? photoUrl;
  final double width;
  final double height;
  final bool isCircle;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Widget placeholder;

  const ProfileAvatar({
    super.key,
    required this.photoUrl,
    required this.width,
    required this.height,
    required this.placeholder,
    this.isCircle = true,
    this.borderRadius,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final String? resolvedUrl = ApiConfig.resolveImageUrl(photoUrl);

    final Widget content = resolvedUrl == null
        ? placeholder
        : Image.network(
            resolvedUrl,
            width: width,
            height: height,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                width: width,
                height: height,
                color: backgroundColor ?? Colors.grey.shade200,
                alignment: Alignment.center,
                child: const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFFFFD329),
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) => placeholder,
          );

    if (isCircle) {
      return SizedBox(
        width: width,
        height: height,
        child: ClipOval(child: content),
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(4),
        child: content,
      ),
    );
  }
}

/// Shared gallery/camera picker and upload helper for customer profile photos.
class ProfilePhotoPickerHelper {
  static final ImagePicker _picker = ImagePicker();

  static Future<void> pickAndUpload({
    required BuildContext context,
    required ValueChanged<bool> onUploadingChanged,
    required ValueChanged<String> onPhotoUploaded,
  }) async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(context.tr('Choose from Gallery')),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: Text(context.tr('Take Photo')),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: Text(context.tr('Cancel')),
                onTap: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        );
      },
    );

    if (source == null || !context.mounted) return;

    XFile? pickedFile;
    try {
      pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Unable to access selected image source.')),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    if (pickedFile == null || !context.mounted) return;

    onUploadingChanged(true);
    final result = await AuthService().uploadProfilePhoto(pickedFile);
    if (!context.mounted) return;
    onUploadingChanged(false);

    if (result['success'] == true) {
      final uploadedUrl = result['profilePhotoUrl']?.toString();
      if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
        onPhotoUploaded(uploadedUrl);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Profile photo updated successfully.')),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? context.tr('Failed to upload profile photo.')),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }
}
