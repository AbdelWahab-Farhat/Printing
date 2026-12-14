import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/widgets/profile_photo_sheet.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/auth/repositories/auth_repository.dart';

/// Sets or removes my own profile photo, as the sheet answered. The signed-in account is
/// replaced by the repository; the answer is that same account.
class ChangeMyPhoto {
  const ChangeMyPhoto(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, AuthUser>> call(ProfilePhotoChange change) =>
      switch (change) {
        ReplaceProfilePhoto(:final file) => _repository.setMyPhoto(
          path: file.path,
          filename: file.name,
        ),
        RemoveProfilePhoto() => _repository.removeMyPhoto(),
      };
}
