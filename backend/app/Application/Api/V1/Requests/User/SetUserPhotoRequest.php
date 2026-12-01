<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\User;

use Illuminate\Foundation\Http\FormRequest;

/**
 * An employee's profile photo — their own, or a colleague's for somebody with `users.manage`.
 *
 * Who may send it is decided on the route, not here. `image` on top of the mime list verifies the
 * file really is one rather than trusting a renamed extension.
 */
class SetUserPhotoRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'photo' => [
                'required',
                'file',
                'image',
                'mimes:'.implode(',', (array) config('media.user_photos.mimes')),
                'max:'.config('media.user_photos.max_kilobytes'),
            ],
        ];
    }
}
