<?php

declare(strict_types=1);

namespace App\Domain\Identity\Actions;

use App\Domain\Identity\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/**
 * Puts a profile photo on an employee, replacing whatever was there.
 *
 * **The old file is deleted**, for the reason `SetProductCategoryImage` gives: nothing anywhere
 * refers to a previous profile photo, so keeping each replaced one would grow storage for no
 * reader.
 *
 * The row is written first and the old object removed afterwards: a delete that fails leaves a
 * stray file on disk — the cheaper failure — while the reverse would leave a row pointing at
 * bytes that are gone.
 */
final class SetUserPhoto
{
    public function __invoke(User $user, UploadedFile $file): User
    {
        $disk = (string) config('media.user_photos.disk');
        $previous = $user->hasPhoto()
            ? ['disk' => (string) $user->photo_disk, 'path' => (string) $user->photo_path]
            : null;

        // A generated name, not the uploaded one: the path is unguessable, and nobody uploading
        // a file gets to choose where it lands.
        $path = $file->storeAs(
            "users/{$user->getKey()}",
            Str::uuid()->toString().'.'.$file->extension(),
            ['disk' => $disk],
        );

        // `forceFill`, not `update`: these columns are written by this action and by
        // RemoveUserPhoto only, so they stay off the fillable list where a request could reach them.
        $user->forceFill([
            'photo_disk' => $disk,
            'photo_path' => $path,
        ])->save();

        if ($previous !== null) {
            Storage::disk($previous['disk'])->delete($previous['path']);
        }

        return $user;
    }
}
