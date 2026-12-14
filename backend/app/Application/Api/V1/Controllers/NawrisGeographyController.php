<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Requests\Carrier\ApproveNawrisGeographyChangeRequest;
use App\Application\Api\V1\Requests\Carrier\SyncNawrisGeographyRequest;
use App\Application\Api\V1\Resources\NawrisGeographyChangeResource;
use App\Application\Api\V1\Resources\NawrisGeographyRunResource;
use App\Application\Api\V1\Resources\OrderResource;
use App\Application\Controller;
use App\Domain\Carrier\CarrierService;
use App\Domain\Carrier\Enums\NawrisGeographyTrigger;
use App\Domain\Carrier\Models\NawrisGeographyChange;
use App\Domain\Carrier\Models\NawrisGeographyRun;
use App\Domain\Delivery\Models\City;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * Nawris geography sync
 *
 * Keeps our cities and regions in step with the courier's governments and areas. The sync runs
 * nightly and applies what is safe; these endpoints start one by hand, show what it found, and let
 * an admin decide what it left waiting.
 *
 * **Reading needs `carrier.view`; starting a run and deciding need `cities.manage`**, because
 * approving a change rewrites which Nawris area one of our cities or regions points at.
 */
class NawrisGeographyController extends Controller
{
    use ResponseTrait;

    public function __construct(private readonly CarrierService $carrier) {}

    /**
     * Sync runs
     *
     * Newest first. The list leaves out each run's `report`; open one run to read it.
     */
    public function runs(Request $request): JsonResponse
    {
        $runs = $this->carrier->geographyRuns()
            ->paginate(min((int) $request->integer('per_page', 25), 100));

        return $this->successWithPagination(NawrisGeographyRunResource::collection($runs));
    }

    /**
     * One sync run
     *
     * With its `report`: the findings, what could not be matched, and the counts. The app polls
     * this while `status` is `running`.
     */
    public function showRun(NawrisGeographyRun $run): JsonResponse
    {
        return $this->success(new NawrisGeographyRunResource($run));
    }

    /**
     * Start a sync
     *
     * Answers 202 at once; the work runs in the background. Refused with 422 while another run is
     * still going. With `dry_run=1` the run reports what it would change and changes nothing.
     */
    public function sync(SyncNawrisGeographyRequest $request): JsonResponse
    {
        $run = $this->carrier->startGeographySync(
            NawrisGeographyTrigger::Manual,
            $request->boolean('dry_run'),
            $request->user()->id,
        );

        return $this->success(new NawrisGeographyRunResource($run), 'بدأت المزامنة', 202);
    }

    /**
     * Changes
     *
     * Filter with `status`: `pending` (default) for what waits on a decision, `applied` for what
     * the sync did by itself, `decided` for what an admin approved or rejected or a newer finding
     * replaced.
     */
    public function changes(Request $request): JsonResponse
    {
        $filter = $request->validate([
            'status' => ['sometimes', Rule::in(['pending', 'applied', 'decided'])],
        ], [
            'status.in' => 'حالة التغييرات غير صالحة',
        ])['status'] ?? 'pending';

        $changes = $this->carrier->geographyChanges($filter)
            ->paginate(min((int) $request->integer('per_page', 25), 100));

        return $this->successWithPagination(NawrisGeographyChangeResource::collection($changes));
    }

    /**
     * Orders a change affects
     *
     * For a city or region that disappeared from Nawris: the orders that use it and have not been
     * sent yet, so each can be given another region. Empty for every other kind of change.
     */
    public function changeOrders(Request $request, NawrisGeographyChange $change): JsonResponse
    {
        $orders = $this->carrier->ordersAwaitingGeographyChange($change)
            ->latest('orders.id')
            ->paginate(min((int) $request->integer('per_page', 25), 100));

        return $this->successWithPagination(OrderResource::collection($orders));
    }

    /**
     * Approve a change
     *
     * Carries it out: links a proposed match, removes the link of something that disappeared, or
     * creates a suggested region (under `name` when given). A change already decided is refused.
     */
    public function approve(ApproveNawrisGeographyChangeRequest $request, NawrisGeographyChange $change): JsonResponse
    {
        $decided = $this->carrier->approveGeographyChange(
            $change,
            $request->user()->id,
            $request->validated('name'),
        );

        return $this->success(new NawrisGeographyChangeResource($decided->load(['city', 'region', 'decidedBy'])), 'تمت الموافقة');
    }

    /**
     * Reject a change
     *
     * The same difference is not raised again.
     */
    public function reject(Request $request, NawrisGeographyChange $change): JsonResponse
    {
        $decided = $this->carrier->rejectGeographyChange($change, $request->user()->id);

        return $this->success(new NawrisGeographyChangeResource($decided->load(['city', 'region', 'decidedBy'])), 'تم الرفض');
    }

    /**
     * Reject every new area of a city
     *
     * For a city whose new Nawris areas we do not want. Answers how many were turned down.
     */
    public function rejectNewAreas(Request $request, City $city): JsonResponse
    {
        $count = $this->carrier->rejectNewAreasFor($city->id, $request->user()->id);

        return $this->success(['rejected' => $count]);
    }
}
