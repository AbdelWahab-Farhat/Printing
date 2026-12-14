<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Two columns that let the timeline be walked backwards — Docs/orders/ORDER-STATUS-UNDO.md §٣٫١.
 *
 * - `undoes_transition_id`: an undo row names the move it took back. Walking the history skips
 *   both, so a second undo goes one step further back instead of walking the order forward again.
 * - `effects`: what the move actually did (drew stock, recorded payment #N, the order columns it
 *   overwrote…). An undo reverses what is written here and never infers it from the status,
 *   because the same status does different things on different visits — «جاهزة للطباعة» draws
 *   stock only the first time.
 *
 * **Backfill: only the links.** Until now three actions wrote undo rows, and each is recognisable
 * because the state machine never makes that move forward: «تم التسوية → تم الاستلام»
 * (UnsettleOrder), «تم الاستلام → anything but تم التسوية» (UndoOrderDelivery) and «إلغاء تام →
 * anything» (ReinstateCancelledOrder). Each order's history is replayed as a stack — a forward
 * move is pushed, an undo pops the most recent live move it matches — which is the same walk
 * `Order::liveTransitions()` does at runtime. Past rows keep `effects` null; the undo action
 * treats null as "an older move" and decides from the order's own columns or refuses by name.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('order_status_transitions', function (Blueprint $table) {
            $table->foreignId('undoes_transition_id')
                ->nullable()
                ->after('user_id')
                ->constrained('order_status_transitions')
                ->nullOnDelete();

            $table->jsonb('effects')->nullable()->after('undoes_transition_id');

            // One undo per move: a second row claiming the same move would make the walk skip
            // a move that only one of them took back.
            $table->unique('undoes_transition_id');
        });

        $this->linkPastUndos();
    }

    public function down(): void
    {
        Schema::table('order_status_transitions', function (Blueprint $table) {
            $table->dropUnique(['undoes_transition_id']);
            $table->dropConstrainedForeignId('undoes_transition_id');
            $table->dropColumn('effects');
        });
    }

    private function linkPastUndos(): void
    {
        $orderIds = DB::table('order_status_transitions')
            ->whereRaw(
                "(from_status = 'settled' and to_status = 'delivered')"
                ." or (from_status = 'delivered' and to_status <> 'settled')"
                ." or from_status = 'cancelled'"
            )
            ->distinct()
            ->pluck('order_id');

        foreach ($orderIds as $orderId) {
            $rows = DB::table('order_status_transitions')
                ->where('order_id', $orderId)
                ->whereNull('deleted_at')
                ->orderBy('id')
                ->get(['id', 'from_status', 'to_status']);

            /** @var list<object{id: int, from_status: ?string, to_status: string}> $live */
            $live = [];

            foreach ($rows as $row) {
                if (! self::isPastUndo($row->from_status, $row->to_status)) {
                    $live[] = $row;

                    continue;
                }

                // The most recent live move into the status this undo came out of.
                for ($i = count($live) - 1; $i >= 0; $i--) {
                    if ($live[$i]->to_status === $row->from_status) {
                        DB::table('order_status_transitions')
                            ->where('id', $row->id)
                            ->update(['undoes_transition_id' => $live[$i]->id]);

                        array_splice($live, $i, 1);

                        break;
                    }
                }
            }
        }
    }

    private static function isPastUndo(?string $from, string $to): bool
    {
        return ($from === 'settled' && $to === 'delivered')
            || ($from === 'delivered' && $to !== 'settled')
            || $from === 'cancelled';
    }
};
