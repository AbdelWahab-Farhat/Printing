import 'package:dayaa/core/files/picked_file.dart';

/// Where a profile photo comes from.
enum ProfilePhotoSource { gallery, camera }

/// Picks one photo for an employee's face, already shrunk on the phone.
///
/// **Its own interface rather than a parameter on `AttachmentPicker`.** That one hands back
/// files exactly as they are — a design must reach the printer untouched — while a face is shown
/// at 56 px at most, so a 4 MB camera photo is shrunk to 512 px before it leaves the phone.
/// Kept apart so neither caller can get the other's behaviour by accident, and so tests fake it
/// without a platform channel.
abstract interface class ProfilePhotoPicker {
  /// The longest side of the uploaded photo, in pixels.
  static const int maxSide = 512;

  /// What the user picked, or null if they backed out — cancelling is not a failure.
  Future<PickedFile?> pick(ProfilePhotoSource source);
}
