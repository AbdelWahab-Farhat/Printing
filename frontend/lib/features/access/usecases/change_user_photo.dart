import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/widgets/profile_photo_sheet.dart';
import 'package:dayaa/features/access/repositories/access_repository.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';

/// Sets or removes a colleague's profile photo, as the sheet answered — `users.manage`.
class ChangeUserPhoto {
  const ChangeUserPhoto(this._repository);

  final AccessRepository _repository;

  Future<Either<Failure, AuthUser>> call(
    int userId,
    ProfilePhotoChange change,
  ) => switch (change) {
    ReplaceProfilePhoto(:final file) => _repository.setUserPhoto(
      userId,
      path: file.path,
      filename: file.name,
    ),
    RemoveProfilePhoto() => _repository.removeUserPhoto(userId),
  };
}
