<?php

declare(strict_types=1);

namespace Tests\Feature\Support;

use App\Domain\Identity\Exceptions\InvalidCredentials;
use App\Support\Exceptions\FailureScope;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Route;
use Tests\TestCase;

/**
 * The request-scoped prefix that names which nested order a 422 belongs to.
 */
class FailureScopeTest extends TestCase
{
    use RefreshDatabase;

    public function test_without_a_scope_field_errors_pass_through(): void
    {
        $scope = new FailureScope;

        $this->assertSame(['vendor_id' => ['m']], $scope->apply('x', ['vendor_id' => ['m']]));
        $this->assertSame([], $scope->apply('x', []));
    }

    public function test_a_scope_prefixes_every_key(): void
    {
        $scope = new FailureScope;
        $scope->enter('orders.2');

        $this->assertSame(
            ['orders.2.vendor_id' => ['m'], 'orders.2.items' => ['n']],
            $scope->apply('x', ['vendor_id' => ['m'], 'items' => ['n']]),
        );
    }

    public function test_a_scope_turns_a_message_only_failure_into_a_keyed_one(): void
    {
        $scope = new FailureScope;
        $scope->enter('orders.2');

        $this->assertSame(['orders.2' => ['رسالة']], $scope->apply('رسالة', []));
    }

    public function test_leave_clears_the_scope(): void
    {
        $scope = new FailureScope;
        $scope->enter('orders.2');
        $scope->leave();

        $this->assertSame(['vendor_id' => ['m']], $scope->apply('x', ['vendor_id' => ['m']]));
    }

    public function test_the_scope_is_registered_as_scoped_in_the_container(): void
    {
        $this->assertSame(app(FailureScope::class), app(FailureScope::class));
    }

    public function test_a_failure_thrown_inside_a_scope_is_rendered_with_prefixed_keys(): void
    {
        Route::middleware('api')->get('/api/v1/testing/scoped', function (): never {
            app(FailureScope::class)->enter('orders.1');

            throw InvalidCredentials::make();
        });

        $response = $this->getJson('/api/v1/testing/scoped');

        $response->assertStatus(422)
            ->assertJson(['errors' => ['orders.1.login' => ['بيانات الدخول غير صحيحة']]]);
    }

    public function test_a_failure_without_a_scope_is_rendered_unchanged(): void
    {
        Route::middleware('api')->get('/api/v1/testing/unscoped', function (): never {
            throw InvalidCredentials::make();
        });

        $response = $this->getJson('/api/v1/testing/unscoped');

        $response->assertStatus(422)
            ->assertJson(['errors' => ['login' => ['بيانات الدخول غير صحيحة']]]);
    }
}
