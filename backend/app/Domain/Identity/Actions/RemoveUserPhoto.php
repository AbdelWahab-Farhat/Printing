<?php

declare(strict_types=1);

namespace App\Domain\Identity\Actions;

use App\Domain\Identity\Models\User;
use Illuminate\Support\Facades\Storage;

/**
 * Takes an employee's profile photo off their account, and off the disk.
 *
 * Idempotent — an account with no photo is already in the state this asks for, and a second tap
 * after a dropped connection must not be an error.
 */
final class RemoveUserPhoto
{
    public function __invoke(User $user): User
    {
        if (! $user->hasPhoto()) {
            return $user;
        }

        $disk = (string) $user->photo_disk;
        $path = (string) $user->photo_path;

        // The row first, for the reason SetUserPhoto gives.
        $user->forceFill([
            'photo_disk' => null,
            'photo_path' => null,
        ])->save();

        Storage::disk($disk)->delete($path);

        return $user;
    }
}
