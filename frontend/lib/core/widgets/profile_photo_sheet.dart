import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/core/files/profile_photo_picker.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the person asked to do with a profile photo.
sealed class ProfilePhotoChange {
  const ProfilePhotoChange();
}

/// Upload this photo in place of whatever is there.
final class ReplaceProfilePhoto extends ProfilePhotoChange {
  const ReplaceProfilePhoto(this.file);

  final PickedFile file;
}

/// Take the photo off; the first letter of the name comes back.
final class RemoveProfilePhoto extends ProfilePhotoChange {
  const RemoveProfilePhoto();
}

enum _Choice { gallery, camera, remove }

/// «الصورة الشخصية» — the gallery, the camera, or removing the photo there is.
///
/// Opens the picker itself, so a caller gets back the finished answer: a photo to upload, a
/// removal, or null when the person backed out at either step (nothing is said about that).
/// The same sheet serves the employee's own photo on the home card and a manager changing a
/// colleague's on the employee page.
Future<ProfilePhotoChange?> pickProfilePhotoChange(
  BuildContext context, {
  required bool hasPhoto,
}) async {
  final choice = await showModalBottomSheet<_Choice>(
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (context) => _ProfilePhotoSheet(hasPhoto: hasPhoto),
  );

  switch (choice) {
    case null:
      return null;
    case _Choice.remove:
      return const RemoveProfilePhoto();
    case _Choice.gallery || _Choice.camera:
      final file = await sl<ProfilePhotoPicker>().pick(
        choice == _Choice.camera
            ? ProfilePhotoSource.camera
            : ProfilePhotoSource.gallery,
      );

      return file == null ? null : ReplaceProfilePhoto(file);
  }
}

class _ProfilePhotoSheet extends StatelessWidget {
  const _ProfilePhotoSheet({required this.hasPhoto});

  final bool hasPhoto;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(8.w, 12.h, 8.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 16.h, 12.w, 8.h),
              child: Text(
                'الصورة الشخصية',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ListTile(
              leading: Icon(AppIcons.photos),
              title: const Text('اختيار من المعرض'),
              onTap: () => Navigator.of(context).pop(_Choice.gallery),
            ),
            ListTile(
              leading: Icon(AppIcons.camera),
              title: const Text('التقاط صورة'),
              onTap: () => Navigator.of(context).pop(_Choice.camera),
            ),
            if (hasPhoto)
              ListTile(
                leading: Icon(AppIcons.delete, color: scheme.error),
                title: Text(
                  'حذف الصورة',
                  style: TextStyle(color: scheme.error),
                ),
                onTap: () => Navigator.of(context).pop(_Choice.remove),
              ),
          ],
        ),
      ),
    );
  }
}
