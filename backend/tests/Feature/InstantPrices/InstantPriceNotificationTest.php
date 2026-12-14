<?php

declare(strict_types=1);

namespace Tests\Feature\InstantPrices;

use App\Domain\Identity\Models\User;
use App\Domain\Notification\DTOs\RenderedNotification;
use App\Domain\Notification\Enums\NotificationType;
use App\Domain\Notification\Listeners\NotifyWhenInstantPricesChange;
use App\Domain\Notification\Models\Notification;
use App\Domain\Order\Actions\RecordInstantPriceRevisions;
use App\Domain\Order\Events\InstantPricesChanged;
use App\Domain\Order\Models\InstantPriceRevision;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Tests\Support\SellsAtTheCounter;
use Tests\Support\WatchesInstantPrices;
use Tests\TestCase;

/**
 * «تحديث سعر البيع الفوري» — branch staff are told when what they sell at changes
 * (INSTANT-PRICES-HANDOVER.md §4.8; spec §6).
 *
 * The listener is queued after commit, so these tests run it directly.
 */
class InstantPriceNotificationTest extends TestCase
{
    use RefreshDatabase;
    use SellsAtTheCounter;
    use WatchesInstantPrices;

    protected function setUp(): void
    {
        parent::setUp();

        $this->registerPermissions();
        $this->travelTo(Carbon::parse('2026-11-01 09:00:00'));
    }

    /**
     * Records what changed and runs the listener on it, as the queue would.
     */
    private function announce(?int $actorId = null): void
    {
        $ids = app(RecordInstantPriceRevisions::class)($actorId);

        app(NotifyWhenInstantPricesChange::class)->handle(new InstantPricesChanged($ids, $actorId));
    }

    /**
     * @return array{0: Notification, 1: RenderedNotification}
     */
    private function rendered(): array
    {
        $notification = Notification::query()->latest('id')->firstOrFail();
        $definition = app($notification->type->definition());

        return [$notification, $definition->render($notification->payload)];
    }

    public function test_a_uniform_change_names_the_old_and_new_price_and_reaches_branch_staff(): void
    {
        // Arrange
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        app(RecordInstantPriceRevisions::class)();
        $employee = $this->branchEmployee($this->counterBranch());
        $bystander = User::factory()->create(['is_active' => true]);
        $admin = User::factory()->create(['is_active' => true]);
        $this->travel(1)->days();
        $this->repriceAll($sizes, '36.000');

        // Act
        $this->announce($admin->id);

        // Assert
        [$notification, $rendered] = $this->rendered();
        $this->assertSame(NotificationType::InstantPriceChanged, $notification->type);
        $this->assertSame('instant_price_revision', $notification->subject_type);
        $this->assertSame('تحديث سعر البيع الفوري', $rendered->title);
        $this->assertSame('أكياس شحن سادة: 32 ← 36 د.ل للكيلو', $rendered->body);
        $this->assertSame('/', $rendered->route);
        $this->assertDatabaseHas('notification_recipients', ['notification_id' => $notification->id, 'user_id' => $employee->id]);
        $this->assertDatabaseMissing('notification_recipients', ['notification_id' => $notification->id, 'user_id' => $bystander->id]);
        $this->assertSame($product->id, $notification->payload['product_id']);
    }

    public function test_one_size_changing_names_the_size(): void
    {
        // Arrange
        [, $sizes] = $this->shippingBags();
        app(RecordInstantPriceRevisions::class)();
        $this->branchEmployee($this->counterBranch());
        $this->travel(1)->days();
        $this->reprice($sizes[3], '40.500');

        // Act
        $this->announce();

        // Assert
        [, $rendered] = $this->rendered();
        $this->assertSame('أكياس شحن سادة — إكسترا: 36 ← 40.5 د.ل للكيلو', $rendered->body);
    }

    public function test_several_sizes_changing_are_counted(): void
    {
        // Arrange
        [, $sizes] = $this->shippingBags(['36.000', '36.000', '36.000', '40.000']);
        app(RecordInstantPriceRevisions::class)();
        $this->branchEmployee($this->counterBranch());
        $this->travel(1)->days();
        $this->reprice($sizes[0], '34.000');
        $this->reprice($sizes[2], '38.000');
        $this->reprice($sizes[3], '42.000');

        // Act
        $this->announce();

        // Assert
        [, $rendered] = $this->rendered();
        $this->assertSame('أكياس شحن سادة: تم تحديث أسعار 3 مقاسات', $rendered->body);
    }

    public function test_a_product_switched_on_is_announced_as_new(): void
    {
        // Arrange
        $this->shippingBags();
        app(RecordInstantPriceRevisions::class)();
        $this->branchEmployee($this->counterBranch());
        $this->travel(1)->days();
        $this->shippingBags(['45.000', '45.000', '45.000', '45.000'], 'أكياس يد داخلية');

        // Act
        $this->announce();

        // Assert
        [, $rendered] = $this->rendered();
        $this->assertSame('أكياس يد داخلية: صنف جديد — 45 د.ل للكيلو', $rendered->body);
    }

    public function test_a_change_no_one_needs_to_read_is_not_announced(): void
    {
        // Arrange — a size taken off sale: it simply leaves the list.
        [, $sizes] = $this->shippingBags();
        app(RecordInstantPriceRevisions::class)();
        $this->branchEmployee($this->counterBranch());
        $this->travel(1)->days();
        $sizes[3]->forceFill(['is_active' => false])->save();

        // Act
        $this->announce();

        // Assert
        $this->assertSame(2, InstantPriceRevision::query()->count());
        $this->assertSame(0, Notification::query()->count());
    }

    public function test_the_same_revision_is_announced_once(): void
    {
        // Arrange
        [, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        app(RecordInstantPriceRevisions::class)();
        $this->branchEmployee($this->counterBranch());
        $this->travel(1)->days();
        $this->repriceAll($sizes, '36.000');
        $ids = app(RecordInstantPriceRevisions::class)();

        // Act — a retried job.
        app(NotifyWhenInstantPricesChange::class)->handle(new InstantPricesChanged($ids, null));
        app(NotifyWhenInstantPricesChange::class)->handle(new InstantPricesChanged($ids, null));

        // Assert
        $this->assertSame(1, Notification::query()->count());
    }

    public function test_the_type_is_listed_with_its_icon_and_label(): void
    {
        // Act
        $type = NotificationType::from('instant_sale.price_changed');

        // Assert
        $this->assertSame('announcement', $type->icon());
        $this->assertSame('تحديث سعر البيع الفوري', $type->label());
    }
}
