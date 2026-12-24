<?php

declare(strict_types=1);

namespace Tests\Unit\EmployeeWallet;

use App\Domain\EmployeeWallet\Support\LibyanIban;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

/**
 * The one rule for a Libyan IBAN: how it is cleaned, checked and shown to somebody who may not
 * read all of it. Arrange - Act - Assert.
 */
class LibyanIbanTest extends TestCase
{
    /** The example published for Libya in the IBAN registry. */
    private const VALID = 'LY83002048000020100120361';

    #[DataProvider('writtenForms')]
    public function test_every_way_of_writing_it_is_cleaned_to_one(string $written): void
    {
        $this->assertSame(self::VALID, LibyanIban::normalize($written));
    }

    /**
     * @return array<string, array{string}>
     */
    public static function writtenForms(): array
    {
        return [
            'as is' => [self::VALID],
            'lower case' => ['ly83002048000020100120361'],
            'in groups of four' => ['LY83 0020 4800 0020 1001 2036 1'],
            'with dashes' => ['LY83-0020-4800-0020-1001-2036-1'],
            'Arabic digits' => ['LY٨٣٠٠٢٠٤٨٠٠٠٠٢٠١٠٠١٢٠٣٦١'],
            'Persian digits' => ['LY۸۳۰۰۲۰۴۸۰۰۰۰۲۰۱۰۰۱۲۰۳۶۱'],
            'copied with direction marks' => ["\u{200F}LY83\u{00A0}0020 4800\u{200B}0020 1001 2036 1\u{202C}"],
        ];
    }

    public function test_a_correct_libyan_iban_is_accepted(): void
    {
        $this->assertTrue(LibyanIban::isValid(self::VALID));
    }

    #[DataProvider('wrongNumbers')]
    public function test_a_wrong_number_is_refused(string $iban): void
    {
        $this->assertFalse(LibyanIban::isValid($iban));
    }

    /**
     * @return array<string, array{string}>
     */
    public static function wrongNumbers(): array
    {
        return [
            'one digit changed' => ['LY83002048000020100120362'],
            'two digits swapped' => ['LY83002048000020100123061'],
            'another country' => ['TN5910006035183598478831'],
            'a character short' => ['LY8300204800002010012036'],
            'a character long' => ['LY830020480000201001203611'],
            'a letter inside' => ['LY8300204800002010012036A'],
            'empty' => [''],
        ];
    }

    public function test_masking_keeps_the_country_the_check_digits_and_the_last_four(): void
    {
        $this->assertSame('LY83 •••• 0361', LibyanIban::mask(self::VALID));
    }

    public function test_masking_a_plain_account_number_keeps_only_its_end(): void
    {
        $this->assertSame('•••• 6789', LibyanIban::mask('00123456789'));
        // Four out of eight would be half the number.
        $this->assertSame('•••• 78', LibyanIban::mask('12345678'));
        $this->assertSame('••••', LibyanIban::mask('12'));
    }
}
