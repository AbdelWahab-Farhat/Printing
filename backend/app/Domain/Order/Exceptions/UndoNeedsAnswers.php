<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Domain\Order\Support\UndoQuestion;
use App\Support\Exceptions\DomainException;

/**
 * The undo dialog left a question unanswered, or answered it with something it does not accept.
 *
 * Reported under `answers.{key}`, so the dialog can mark the very box.
 */
final class UndoNeedsAnswers extends DomainException
{
    /** @var array<string, list<string>> */
    private array $errors = [];

    /** @param  list<UndoQuestion>  $questions */
    public static function for(array $questions): self
    {
        $exception = new self('أجب عن أسئلة التراجع أولاً');

        foreach ($questions as $question) {
            $exception->errors["answers.{$question->key}"] = ["مطلوب: {$question->label}"];
        }

        return $exception;
    }

    /** @return array<string, list<string>> */
    public function fieldErrors(): array
    {
        return $this->errors;
    }
}
