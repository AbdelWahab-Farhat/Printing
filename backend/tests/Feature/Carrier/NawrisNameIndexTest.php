<?php

declare(strict_types=1);

namespace Tests\Feature\Carrier;

use App\Domain\Carrier\Support\NawrisNameIndex;
use Tests\TestCase;

/**
 * Finding one of their rows for one of our names — the matching alone, with no HTTP and no database.
 *
 * Arrange - Act - Assert throughout.
 */
class NawrisNameIndexTest extends TestCase
{
    public function test_finds_a_name_after_arabic_normalisation(): void
    {
        // Arrange
        $index = NawrisNameIndex::of([['id' => 7, 'name' => 'الزاويه']]);

        // Act
        $found = $index->find('الزاوية');

        // Assert
        $this->assertSame(['id' => '7', 'name' => 'الزاويه', 'approximate' => false], $found);
    }

    public function test_matches_through_a_routing_suffix(): void
    {
        // Arrange
        $index = NawrisNameIndex::of([['id' => 8, 'name' => 'اجدابيا(s444)']]);

        // Act
        $found = $index->find('أجدابيا');

        // Assert
        $this->assertSame(['id' => '8', 'name' => 'اجدابيا(s444)', 'approximate' => false], $found);
    }

    public function test_a_near_miss_is_marked_approximate(): void
    {
        // Arrange
        $index = NawrisNameIndex::of([['id' => 3, 'name' => 'صلاح الدين']]);

        // Act
        $found = $index->find('صلاج الدين');

        // Assert
        $this->assertNotNull($found);
        $this->assertTrue($found['approximate']);
        $this->assertSame('صلاح الدين', $found['name']);
    }

    public function test_a_tie_is_refused(): void
    {
        // Arrange — both of theirs are one letter from ours.
        $index = NawrisNameIndex::of([
            ['id' => 1, 'name' => 'ابجر'],
            ['id' => 2, 'name' => 'ابجز'],
        ]);

        // Act
        $found = $index->find('ابجد');

        // Assert
        $this->assertNull($found);
    }

    public function test_the_suffix_is_stripped_in_square_brackets_too(): void
    {
        // Arrange - their areas bracket the routing code: «إقزير[S5]», where a government reads «الخمس(S7)».
        $index = NawrisNameIndex::of([['id' => 900, 'name' => 'إقزير[S5]']]);

        // Act
        $found = $index->find('إقزير');

        // Assert
        $this->assertSame(['id' => '900', 'name' => 'إقزير[S5]', 'approximate' => false], $found);
    }

    public function test_an_underscore_where_we_write_a_space_still_matches(): void
    {
        // Arrange
        $index = NawrisNameIndex::of([['id' => 232, 'name' => 'ضواحي_طرابلس']]);

        // Act
        $found = $index->find('ضواحي طرابلس');

        // Assert
        $this->assertSame(['id' => '232', 'name' => 'ضواحي_طرابلس', 'approximate' => false], $found);
    }

    public function test_a_definite_article_on_one_side_only_still_matches(): void
    {
        // Arrange
        $index = NawrisNameIndex::of([['id' => 8, 'name' => 'قصر خيار(s8)']]);

        // Act
        $found = $index->find('قصر الخيار');

        // Assert
        $this->assertSame(['id' => '8', 'name' => 'قصر خيار(s8)', 'approximate' => false], $found);
    }

    public function test_two_of_theirs_that_collapse_to_one_are_never_picked_between(): void
    {
        // Arrange - the article pass must not choose between «البيضاء» and «بيضاء».
        $index = NawrisNameIndex::of([['id' => 7, 'name' => 'البيضاء'], ['id' => 8, 'name' => 'بيضاء']]);

        // Act
        $found = $index->find('بيضاءالجبل');

        // Assert
        $this->assertNull($found);
    }

    public function test_by_id_and_by_exact_name_do_not_normalise(): void
    {
        // Arrange
        $index = NawrisNameIndex::of([['id' => 7, 'name' => 'الزاويه']]);

        // Act & Assert
        $this->assertNull($index->byExactName('الزاوية'));
        $this->assertSame(['id' => '7', 'name' => 'الزاويه'], $index->byExactName('الزاويه'));
        $this->assertSame(['id' => '7', 'name' => 'الزاويه'], $index->byId('7'));
        $this->assertNull($index->byId('8'));
        $this->assertSame([['id' => '7', 'name' => 'الزاويه']], $index->all());
    }
}
