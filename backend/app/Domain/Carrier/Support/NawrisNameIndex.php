<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Support;


/**
 * One list of their rows (governments, or the areas of one government), searchable by name.
 *
 * **Their whole row, not just the name.** Both are needed and for different reasons: the name is
 * what `add-order` validates against and is therefore what we store, while `get-area` is keyed by
 * the id — so a city matched by name is read for its areas by number.
 *
 * **Three passes, each only reached when the one before it found nothing:** exact after
 * normalisation, exact again without the articles, and finally a nearest-name guess — the only one
 * of the three that is a guess, and the only one that sets `approximate`.
 *
 * Built once per list and read many times, so a run pays for the normalisation once.
 */
final class NawrisNameIndex
{
    /**
     * @param  list<array{id: string, name: string}>  $all  every row of theirs with a name, in their order
     * @param  array<string, array<string, mixed>>  $strict  their rows keyed by normalised name
     * @param  array<string, array<string, mixed>>  $loose  their rows keyed by article-free name
     */
    private function __construct(
        private readonly array $all,
        private readonly array $strict,
        private readonly array $loose,
    ) {}

    /**
     * Their rows keyed by the normalised name.
     *
     * A name they list twice keeps the first: a duplicate is their data problem, and picking the
     * later one silently would make this run's answer depend on their ordering.
     *
     * @param  list<array<string, mixed>>  $rows  their rows, each with 'id' and 'name'
     */
    public static function of(array $rows): self
    {
        $all = [];
        $strict = [];
        $loose = [];
        $ambiguous = [];

        foreach ($rows as $row) {
            $raw = isset($row['name']) ? (string) $row['name'] : '';

            if ($raw !== '') {
                $all[] = [
                    'id' => isset($row['id']) ? (string) $row['id'] : '',
                    'name' => $raw,
                ];
            }

            $name = ArabicName::normalize($raw);

            if ($name === '' || isset($strict[$name])) {
                continue;
            }

            $strict[$name] = $row;

            // The article pass, built beside the strict one so a collision can be seen. Two of
            // their names that collapse together are removed from it entirely — «البيضاء» and
            // «بيضاء» may be two towns, and picking one silently is the failure this whole class
            // is arranged to avoid.
            $bare = ArabicName::withoutArticles($raw);

            if (isset($loose[$bare])) {
                $ambiguous[$bare] = true;

                continue;
            }

            $loose[$bare] = $row;
        }

        return new self($all, $strict, array_diff_key($loose, $ambiguous));
    }

    /**
     * Their row for one of ours, or null.
     *
     * @return array{id: string, name: string, approximate: bool}|null
     */
    public function find(?string $ours): ?array
    {
        $row = $this->strict[ArabicName::normalize($ours)]
            ?? $this->loose[ArabicName::withoutArticles($ours)]
            ?? null;

        $approximate = false;

        if ($row === null) {
            $row = $this->nearest((string) $ours);
            $approximate = $row !== null;
        }

        if ($row === null) {
            return null;
        }

        $name = isset($row['name']) ? (string) $row['name'] : '';

        return $name === ''
            ? null
            : [
                'id' => isset($row['id']) ? (string) $row['id'] : '',
                'name' => $name,
                'approximate' => $approximate,
            ];
    }

    /**
     * Their row by its exact id.
     *
     * @return array{id: string, name: string}|null
     */
    public function byId(?string $remoteId): ?array
    {
        if ($remoteId === null || $remoteId === '') {
            return null;
        }

        foreach ($this->all as $row) {
            if ($row['id'] === $remoteId) {
                return $row;
            }
        }

        return null;
    }

    /**
     * Their row by its name, byte for byte — no normalisation, no routing suffix stripped.
     *
     * @return array{id: string, name: string}|null
     */
    public function byExactName(?string $name): ?array
    {
        if ($name === null || $name === '') {
            return null;
        }

        foreach ($this->all as $row) {
            if ($row['name'] === $name) {
                return $row;
            }
        }

        return null;
    }

    /** @return list<array{id: string, name: string}> */
    public function all(): array
    {
        return $this->all;
    }

    /** An id that is present and not an empty string — the same test dispatch makes. */
    public static function mapped(?string $id): ?string
    {
        return $id !== null && trim($id) !== '' ? $id : null;
    }

    /**
     * The one name of theirs close enough to ours to be a misspelling of it — or null.
     *
     * **Two rules, and the second matters more than the first.**
     *
     * *Close enough* is one letter per five, and never fewer than one: «صلاج الدين» reaches
     * «صلاح الدين» and «ززواغة» reaches «زواغة», while «تساوة» does not reach «هراوة» three
     * letters away. Scaling with length is what keeps a short name strict — on four letters a
     * fixed budget of two would put half the alphabet within reach.
     *
     * *And unambiguous.* Two of their names tied at the best distance means neither is chosen.
     * A tie is precisely the case where a guess is worth least and costs most, and picking one by
     * array order would make the answer depend on how they happened to sort their list.
     *
     * **This pass is a guess, and it is reported as one.** The sync raises every pair it produces as
     * a proposal so the run can be read by somebody who knows the country;
     * an approximate match on a *city* puts a parcel in another town, and the only defence
     * against that is that a human sees the sentence «س ← ص» before parcels start moving.
     *
     * @return array<string, mixed>|null
     */
    private function nearest(string $ours): ?array
    {
        $name = ArabicName::normalize($ours);

        if ($name === '') {
            return null;
        }

        $budget = max(1, intdiv(mb_strlen($name), 5));

        $best = null;
        $bestDistance = $budget + 1;
        $tied = false;

        foreach ($this->strict as $theirs => $row) {
            $distance = ArabicName::distance($name, (string) $theirs);

            if ($distance > $budget) {
                continue;
            }

            if ($distance < $bestDistance) {
                $best = $row;
                $bestDistance = $distance;
                $tied = false;

                continue;
            }

            if ($distance === $bestDistance) {
                $tied = true;
            }
        }

        return $tied ? null : $best;
    }
}
