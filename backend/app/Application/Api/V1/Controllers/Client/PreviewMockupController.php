<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers\Client;

use App\Application\Api\V1\Resources\Client\ClientPreviewMockupResource;
use App\Application\Controller;
use App\Domain\Preview\PreviewMockupService;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;

/**
 * Preview mockups
 *
 * The products the design preview draws a customer's artwork on. Read-only; staff manage the
 * list elsewhere.
 */
class PreviewMockupController extends Controller
{
    use ResponseTrait;

    public function __construct(private readonly PreviewMockupService $mockups) {}

    /**
     * The active mockups
     *
     * In the order staff arranged them. Never paged.
     */
    public function index(): JsonResponse
    {
        return $this->success(ClientPreviewMockupResource::collection($this->mockups->active()));
    }
}
