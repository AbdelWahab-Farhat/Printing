<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Media disk
    |--------------------------------------------------------------------------
    |
    | Where newly uploaded product images are written. Local development uses the
    | `public` disk; production will set MEDIA_DISK=s3.
    |
    | Moving to S3 is three steps and no code change:
    |   1. composer require league/flysystem-aws-s3-v3
    |   2. set AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY / AWS_DEFAULT_REGION / AWS_BUCKET
    |   3. set MEDIA_DISK=s3
    |
    | Each image row records the disk it was written to, so flipping this value only
    | affects *new* uploads. Images already on the old disk keep resolving from it, which
    | means the switch needs no migration and no downtime.
    |
    */

    'disk' => env('MEDIA_DISK', 'public'),

    /*
    |--------------------------------------------------------------------------
    | Temporary URL lifetime
    |--------------------------------------------------------------------------
    |
    | Used only by disks that sign their URLs, such as a private S3 bucket. Public
    | disks ignore it and return a plain permanent URL.
    |
    */

    'temporary_url_minutes' => (int) env('MEDIA_TEMPORARY_URL_MINUTES', 60),

    /*
    |--------------------------------------------------------------------------
    | Product image constraints
    |--------------------------------------------------------------------------
    */

    /*
    |--------------------------------------------------------------------------
    | Customer design constraints
    |--------------------------------------------------------------------------
    |
    | A customer's artwork — the image or PDF printed on their bags.
    |
    | **A different disk from product images, deliberately.** A product photo is the
    | business's own marketing and belongs on a public disk. A design is the customer's
    | property, and the `public` disk hands out permanent unauthenticated URLs — one leaked
    | path is a competitor holding somebody's print file. `local` is storage/app/private;
    | production points this at S3 with private visibility, and the signed-URL lifetime
    | above then applies.
    |
    | One size limit for both kinds, not two. Every limit here is mirrored as a pre-flight
    | check in the app, so a second number is a third place that has to agree.
    |
    | `svg` is absent on purpose and must stay absent: an SVG is an HTML document, and one
    | served from our own origin is stored XSS.
    |
    */

    'customer_designs' => [
        'disk' => env('MEDIA_DESIGNS_DISK', 'local'),
        'max_kilobytes' => (int) env('MEDIA_DESIGN_MAX_KILOBYTES', 25600),
        'mimes' => ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
        'mimetypes' => ['application/pdf', 'image/jpeg', 'image/png', 'image/webp'],
        'max_per_customer' => (int) env('MEDIA_DESIGNS_MAX_PER_CUSTOMER', 50),
    ],

    /*
    |--------------------------------------------------------------------------
    | Payment receipt constraints
    |--------------------------------------------------------------------------
    |
    | The scanned receipt (الواصل) proving a bank transfer landed. Required on a transfer
    | and accepted on any other method.
    |
    | **PDF or an image, the same shapes as a customer design.** This began as PDF-only —
    | the document a bank produces — but the receipt that actually arrives here is a phone
    | photograph or a banking-app screenshot sent over WhatsApp, and refusing those meant
    | refusing the proof the business actually holds. The business asked for images
    | (2026-08-22), so the photograph is now evidence, not a liability.
    |
    | `svg` is absent and must stay absent, exactly as it is for designs: an SVG is an
    | HTML document, and one served from our own origin is stored XSS.
    |
    | **Private disk, like customer designs and unlike product photos.** A receipt carries
    | somebody's bank details, and the `public` disk hands out permanent unauthenticated
    | URLs. `local` is storage/app/private; production points this at S3 with private
    | visibility, and the signed-URL lifetime above then applies.
    |
    */

    'payment_receipts' => [
        'disk' => env('MEDIA_RECEIPTS_DISK', 'local'),
        'max_kilobytes' => (int) env('MEDIA_RECEIPT_MAX_KILOBYTES', 10240),
        'mimes' => ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
        'mimetypes' => ['application/pdf', 'image/jpeg', 'image/png', 'image/webp'],
    ],

    /*
    |--------------------------------------------------------------------------
    | Design ticket file constraints
    |--------------------------------------------------------------------------
    |
    | The files that travel on a design ticket: what the employee sent as a brief, and each
    | version the designer uploaded.
    |
    | **The same disk as customer designs, on purpose.** These are work-in-progress files
    | for a named customer, and an approved one is promoted into `customer_designs` by
    | pointing at the object where it already lies rather than moving it. Sharing the disk
    | is what makes that promotion a row insert instead of a file operation that can fail
    | halfway. Private for the same reason designs are: a leaked path is a competitor
    | holding somebody's artwork.
    |
    | The size limit and the accepted types match designs exactly. A designer uploads the
    | same kind of file the customer's library will hold, and two different numbers would
    | mean a version that could be reviewed and then refused at the moment of approval.
    |
    | `svg` is absent and must stay absent, exactly as it is for designs and receipts: an
    | SVG is an HTML document, and one served from our own origin is stored XSS.
    |
    */

    'design_tickets' => [
        'disk' => env('MEDIA_DESIGNS_DISK', 'local'),
        'max_kilobytes' => (int) env('MEDIA_DESIGN_MAX_KILOBYTES', 25600),
        /*
        | Every image the app can actually draw, and PDF.
        |
        | **Wider than `customer_designs` above, and deliberately.** A brief is whatever the
        | employee has to hand — a screenshot, a photo of a printed bag — while that block
        | governs the customer's own library, which `DesignRules` in the Flutter app duplicates
        | and a contract test holds to the letter.
        |
        | **The list is bounded by the viewer, not by generosity.** A file accepted here is
        | filed as an image and drawn inline on the ticket, so a format Flutter cannot decode
        | would upload perfectly and then show the reviewer a broken box — worse than a refusal
        | at the door. That rules out HEIC, HEIF and TIFF. The case that would have wanted HEIC
        | — a designer photographing a printed proof — is covered anyway: `image_picker`
        | re-encodes to JPEG on iOS, so both the camera and the photo library hand over a JPEG
        | whatever the phone stored.
        |
        | **SVG is out for a different reason**: it is XML, it can carry script, and these files
        | are served back through signed URLs.
        |
        | `DesignKind::fromMimeType()` has to be taught every type added here — it throws on one
        | it does not know, which is a 500 on the first file anybody sends.
        */
        'mimes' => ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'gif', 'bmp'],
        'mimetypes' => [
            'application/pdf',
            'image/jpeg',
            'image/png',
            'image/webp',
            'image/gif',
            'image/bmp',
        ],

        /*
        | How many files one ticket may carry, briefs and versions together.
        |
        | A cap for the reason customer designs have one: they travel inside every
        | `GET /design-tickets/{id}`, so an unbounded ticket makes its own detail response
        | heavier for everybody who opens it. Generous, because a ticket that hit its limit
        | mid-revision would strand work — the number exists to stop a runaway loop, not to
        | ration a conversation.
        */
        'max_files_per_ticket' => (int) env('MEDIA_DESIGN_TICKET_MAX_FILES', 60),

        // مرفقاتُ الطلب مع إنشائه (`files[]` على `POST design-tickets`): عشرةٌ على الأكثر، كألبوم
        // المحادثة. وما زاد يُرفق من شاشة التذكرة بعدها.
        'max_files_on_create' => 10,

        /*
        | A version is two images or more (DESIGN-VERSION-IMAGES.md, owner 2026-11-20).
        |
        | **Images only, and narrower than the list above.** Every image of an approved version
        | is drawn on the order card, so a PDF cannot be one of them; GIF and BMP add nothing to a
        | print design. A print PDF still goes in the ticket chat.
        |
        | The maximum keeps the card's cover strip to two rows.
        */
        'version_mimes' => ['jpg', 'jpeg', 'png', 'webp'],
        'version_mimetypes' => ['image/jpeg', 'image/png', 'image/webp'],
        'min_version_images' => 2,
        'max_version_images' => 6,
    ],

    /*
    |--------------------------------------------------------------------------
    | مرفقات محادثة الدعم
    |--------------------------------------------------------------------------
    |
    | صورةٌ أو PDF في رسالةٍ من أيّ الطرفين — صورةُ طلبيةٍ وصلت تالفة، أو التصميمُ
    | الذي يريده العميل، أو عرضُ سعرٍ يرسله المحل.
    |
    | **قرصٌ خاص كالتصاميم والإيصالات.** ما يُرسل في محادثة دعمٍ قد يكون فاتورةً
    | فيها رقمُ حساب، أو ملفَّ طباعةٍ هو ملكُ صاحبه؛ والقرص العام يوزّع روابط دائمة
    | بلا توقيع. `local` هو storage/app/private، ويُقدَّم برابطٍ موقَّع ينتهي.
    |
    | **الحدّ نفسه الذي للتصاميم**، لأن التصميم نفسه قد يُرسل من هنا. وكل حدٍّ هنا
    | يقابله فحصٌ مسبق في التطبيق، فرقمٌ ثانٍ مكانٌ ثالث يجب أن يتفق.
    |
    | `svg` غائبٌ ويبقى غائباً: SVG مستندُ HTML، ومستندٌ يُقدَّم من نطاقنا XSS مخزَّن.
    |
    */

    'ticket_attachments' => [
        'disk' => env('MEDIA_TICKET_ATTACHMENTS_DISK', 'local'),
        'max_kilobytes' => (int) env('MEDIA_TICKET_ATTACHMENT_MAX_KILOBYTES', 25600),
        'mimes' => ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
        'mimetypes' => ['application/pdf', 'image/jpeg', 'image/png', 'image/webp'],
    ],

    /*
    | محادثات الموظفين — التذاكر الداخلية ومحادثة تذكرة التصميم: صورٌ ورسائل صوتية فقط
    | (INTERNAL-TICKETS-DESIGN §٢، DESIGN-TICKET-CHAT §٣). حدودٌ واحدة للمحادثتين.
    |
    | **حدّان لا حدٌّ واحد**، كما في بريمولا. الصورة ١٠ ميغابايت — بريمولا ٢، لكن هذا التطبيق لا
    | يصغّر الصور قبل رفعها، وصورة الكاميرا ٣–٥ ميغابايت. والصوت ٦ ميغابايت: المسجّل يكتب نحو ٦
    | كيلوبايت في الثانية، فخمس دقائق نحو ١٫٨ ميغابايت، والباقي هامشٌ لهاتفٍ يكتب بصيغةٍ أثقل.
    | **هذا الحدّ هو حدُّ الصوت الحقيقي**؛ المدّة التي يرسلها الهاتف للعرض وحده، وقد يكذب فيها.
    |
    | المتغيّران باسم التذاكر الداخلية لأنها سبقت إليهما، وتغييرُ اسميهما كان سيكسر `.env` على
    | السيرفرات بلا فائدة.
    */
    'chat_attachments' => [
        'image_max_kilobytes' => (int) env('MEDIA_INTERNAL_TICKET_IMAGE_MAX_KILOBYTES', 10240),
        'voice_max_kilobytes' => (int) env('MEDIA_INTERNAL_TICKET_VOICE_MAX_KILOBYTES', 6144),
        'voice_max_seconds' => 300,
        // ما يرسمه التطبيق تحت الرسالة الصوتية: ٤٨ عموداً، كبريمولا.
        'waveform_bars' => 48,
        // ألبومٌ في رسالةٍ واحدة (`files[]`)، كبريمولا: عشرُ صورٍ على الأكثر.
        'max_images_per_message' => 10,
    ],

    'internal_ticket_attachments' => [
        'disk' => env('MEDIA_INTERNAL_TICKET_ATTACHMENTS_DISK', 'local'),
        // صورُ «تذكرة جديدة».
        'max_opening_images' => 4,
    ],

    // قرصٌ خاص كالتذاكر الداخلية: ما يقوله الطالب والمصمّم بينهما لا يُوزَّع برابطٍ دائم.
    'design_ticket_message_attachments' => [
        'disk' => env('MEDIA_DESIGN_TICKET_MESSAGE_ATTACHMENTS_DISK', 'local'),
    ],

    'product_images' => [
        'max_kilobytes' => (int) env('MEDIA_MAX_KILOBYTES', 5120),
        'mimes' => ['jpeg', 'jpg', 'png', 'webp'],

        /*
        | How many photographs one product may carry.
        |
        | A cap rather than none, for the reason customer designs have one: the images travel
        | inside every `GET /products/{id}`, so an unbounded product makes its own detail
        | response heavier for everybody who opens it — including the catalogue screens that
        | only ever draw the primary.
        |
        | Five was the business's own figure (2026-08-23): enough for the bag from each side
        | plus a colour or two, and few enough that the grid on a phone stays one screen.
        | Raising it is this number and nothing else — the app reads the same cap through
        | `ProductImageRules`, and a contract test fails when the two drift apart.
        */
        'max_per_product' => (int) env('MEDIA_MAX_IMAGES_PER_PRODUCT', 5),
    ],

    /*
    |--------------------------------------------------------------------------
    | Employee profile photos
    |--------------------------------------------------------------------------
    |
    | **The public media disk by default, unlike designs and receipts.** A signed URL changes
    | every time it is issued, which defeats the app's image cache: every face on every screen
    | would download again on each visit. The path is a random UUID, so a URL is not guessable;
    | whoever holds one can open it without signing in, which is the accepted cost.
    |
    | Its own key so the owner can move faces to a private disk later with a config change —
    | each row records the disk it was written to, so old photos keep resolving.
    |
    | The app shrinks a photo to 512 px before uploading it, so the size limit only ever stops
    | an upload that skipped that step.
    */

    'user_photos' => [
        'disk' => env('MEDIA_USER_PHOTOS_DISK', env('MEDIA_DISK', 'public')),
        'max_kilobytes' => (int) env('MEDIA_USER_PHOTO_MAX_KILOBYTES', 5120),
        'mimes' => ['jpeg', 'jpg', 'png', 'webp'],
    ],

];
