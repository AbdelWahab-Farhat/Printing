<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

use App\Domain\Order\Enums\BundleDeliveryField;
use App\Domain\Order\Enums\DeliveryPayer;
use App\Domain\Order\Models\Order;

/**
 * The delivery details of one order, as {@see BundleDeliveryField} groups them.
 *
 * Text is compared trimmed, with an empty string read as null, the way {@see OrderData} reads it
 * on the way in: an older row holding '' or a trailing space is not a difference.
 */
final readonly class BundleDeliveryValues
{
    public function __construct(
        public int $cityId,
        public ?int $regionId,
        public ?string $addressDetails,
        public ?string $recipientName,
        public ?string $recipientPhone,
        public ?DeliveryPayer $deliveryPaidBy,
    ) {}

    public static function of(Order $order): self
    {
        return new self(
            cityId: (int) $order->city_id,
            regionId: $order->region_id === null ? null : (int) $order->region_id,
            addressDetails: self::text($order->address_details),
            recipientName: self::text($order->recipient_name),
            recipientPhone: self::text($order->recipient_phone),
            deliveryPaidBy: $order->delivery_paid_by,
        );
    }

    /**
     * What an edit asks the order to become. The payer is the order's own: the edit never moves it.
     */
    public static function fromEdit(OrderData $data, Order $order): self
    {
        return new self(
            cityId: $data->cityId,
            regionId: $data->regionId,
            addressDetails: $data->addressDetails,
            recipientName: $data->recipientName,
            recipientPhone: $data->recipientPhone,
            deliveryPaidBy: $order->delivery_paid_by,
        );
    }

    /**
     * The fields, among [$among], on which these values and [$other] disagree.
     *
     * @param  list<BundleDeliveryField>  $among
     * @return list<BundleDeliveryField>
     */
    public function differencesFrom(self $other, array $among): array
    {
        return array_values(array_filter($among, fn (BundleDeliveryField $field): bool => match ($field) {
            BundleDeliveryField::Address => $this->movesDestinationOf($other)
                || $this->addressDetails !== $other->addressDetails,
            BundleDeliveryField::RecipientPhone => $this->recipientPhone !== $other->recipientPhone,
            BundleDeliveryField::RecipientName => $this->recipientName !== $other->recipientName,
            BundleDeliveryField::DeliveryPayer => $this->deliveryPaidBy !== $other->deliveryPaidBy,
        }));
    }

    /** Whether the city or the region differs: the part of the address that can freeze. */
    public function movesDestinationOf(self $other): bool
    {
        return $this->cityId !== $other->cityId || $this->regionId !== $other->regionId;
    }

    /**
     * [$data] with these values written over the fields named, for an order taken straight into a
     * bundle.
     *
     * @param  list<BundleDeliveryField>  $fields
     */
    public function writtenOver(OrderData $data, array $fields): OrderData
    {
        $values = get_object_vars($data);

        if (in_array(BundleDeliveryField::Address, $fields, true)) {
            $values['cityId'] = $this->cityId;
            $values['regionId'] = $this->regionId;
            $values['addressDetails'] = $this->addressDetails;
        }

        if (in_array(BundleDeliveryField::RecipientPhone, $fields, true)) {
            $values['recipientPhone'] = $this->recipientPhone;
        }

        if (in_array(BundleDeliveryField::RecipientName, $fields, true)) {
            $values['recipientName'] = $this->recipientName;
        }

        if (in_array(BundleDeliveryField::DeliveryPayer, $fields, true)) {
            $values['deliveryPaidBy'] = $this->deliveryPaidBy;
        }

        return new OrderData(...$values);
    }

    private static function text(mixed $value): ?string
    {
        $trimmed = trim((string) ($value ?? ''));

        return $trimmed === '' ? null : $trimmed;
    }
}
