import 'package:dayaa_client/core/config/app_config.dart';
import 'package:dayaa_client/core/files/attachment_picker.dart';
import 'package:dayaa_client/core/files/attachment_picker_impl.dart';
import 'package:dayaa_client/core/files/attachment_store.dart';
import 'package:dayaa_client/core/files/attachment_store_impl.dart';
import 'package:dayaa_client/core/files/device_saver.dart';
import 'package:dayaa_client/core/files/device_saver_impl.dart';
import 'package:dayaa_client/core/network/api_endpoints.dart';
import 'package:dayaa_client/core/network/dio_client.dart';
import 'package:dayaa_client/core/push/push_service.dart';
import 'package:dayaa_client/core/realtime/channel_signer.dart';
import 'package:dayaa_client/core/realtime/pusher_realtime_client.dart';
import 'package:dayaa_client/core/realtime/realtime_client.dart';
import 'package:dayaa_client/core/storage/token_storage.dart';
import 'package:dayaa_client/core/theme/theme_mode_cubit.dart';
import 'package:dayaa_client/features/auth/presentation/viewmodel/login_cubit.dart';
import 'package:dayaa_client/features/auth/presentation/viewmodel/register_cubit.dart';
import 'package:dayaa_client/features/auth/repositories/auth_repository.dart';
import 'package:dayaa_client/features/auth/repositories/auth_repository_impl.dart';
import 'package:dayaa_client/features/auth/usecases/get_current_customer.dart';
import 'package:dayaa_client/features/auth/usecases/has_stored_session.dart';
import 'package:dayaa_client/features/auth/usecases/login.dart';
import 'package:dayaa_client/features/auth/usecases/logout.dart';
import 'package:dayaa_client/features/auth/usecases/register.dart';
import 'package:dayaa_client/features/badges/presentation/viewmodel/badges_cubit.dart';
import 'package:dayaa_client/features/badges/repositories/badge_repository.dart';
import 'package:dayaa_client/features/badges/repositories/badge_repository_impl.dart';
import 'package:dayaa_client/features/badges/usecases/get_badges.dart';
import 'package:dayaa_client/features/billboards/presentation/viewmodel/billboard_cubit.dart';
import 'package:dayaa_client/features/billboards/repositories/billboard_repository.dart';
import 'package:dayaa_client/features/billboards/repositories/billboard_repository_impl.dart';
import 'package:dayaa_client/features/billboards/usecases/get_billboards.dart';
import 'package:dayaa_client/features/catalog/presentation/viewmodel/product_detail_cubit.dart';
import 'package:dayaa_client/features/catalog/presentation/viewmodel/products_cubit.dart';
import 'package:dayaa_client/features/catalog/repositories/catalog_repository.dart';
import 'package:dayaa_client/features/catalog/repositories/catalog_repository_impl.dart';
import 'package:dayaa_client/features/catalog/usecases/browse_products.dart';
import 'package:dayaa_client/features/catalog/usecases/get_product.dart';
import 'package:dayaa_client/features/catalog/usecases/list_categories.dart';
import 'package:dayaa_client/features/catalog/usecases/quote_price.dart';
import 'package:dayaa_client/features/delivery/repositories/delivery_repository.dart';
import 'package:dayaa_client/features/delivery/repositories/delivery_repository_impl.dart';
import 'package:dayaa_client/features/delivery/usecases/list_cities.dart';
import 'package:dayaa_client/features/designs/presentation/viewmodel/designs_cubit.dart';
import 'package:dayaa_client/features/designs/repositories/design_repository.dart';
import 'package:dayaa_client/features/designs/repositories/design_repository_impl.dart';
import 'package:dayaa_client/features/designs/usecases/choose_design_colors.dart';
import 'package:dayaa_client/features/designs/usecases/list_designs.dart';
import 'package:dayaa_client/features/designs/usecases/remove_design.dart';
import 'package:dayaa_client/features/designs/usecases/rename_design.dart';
import 'package:dayaa_client/features/designs/usecases/save_design_to_device.dart';
import 'package:dayaa_client/features/designs/usecases/upload_design.dart';
import 'package:dayaa_client/features/home/presentation/viewmodel/active_orders_cubit.dart';
import 'package:dayaa_client/features/notifications/repositories/notifications_repository.dart';
import 'package:dayaa_client/features/notifications/repositories/notifications_repository_impl.dart';
import 'package:dayaa_client/features/notifications/usecases/register_device_token.dart';
import 'package:dayaa_client/features/notifications/usecases/release_device_token.dart';
import 'package:dayaa_client/features/orders/presentation/viewmodel/cart_cubit.dart';
import 'package:dayaa_client/features/orders/presentation/viewmodel/order_detail_cubit.dart';
import 'package:dayaa_client/features/orders/presentation/viewmodel/order_notes_cubit.dart';
import 'package:dayaa_client/features/orders/presentation/viewmodel/orders_cubit.dart';
import 'package:dayaa_client/features/orders/presentation/viewmodel/place_order_cubit.dart';
import 'package:dayaa_client/features/orders/repositories/order_notes_repository.dart';
import 'package:dayaa_client/features/orders/repositories/order_notes_repository_impl.dart';
import 'package:dayaa_client/features/orders/repositories/order_repository.dart';
import 'package:dayaa_client/features/orders/repositories/order_repository_impl.dart';
import 'package:dayaa_client/features/orders/usecases/browse_orders.dart';
import 'package:dayaa_client/features/orders/usecases/choose_order_deposit.dart';
import 'package:dayaa_client/features/orders/usecases/get_order.dart';
import 'package:dayaa_client/features/orders/usecases/list_active_orders.dart';
import 'package:dayaa_client/features/orders/usecases/place_order.dart';
import 'package:dayaa_client/features/orders/usecases/quote_basket.dart';
import 'package:dayaa_client/features/orders/usecases/read_order_notes.dart';
import 'package:dayaa_client/features/shops/models/shop.dart';
import 'package:dayaa_client/features/shops/presentation/viewmodel/shop_form_cubit.dart';
import 'package:dayaa_client/features/shops/presentation/viewmodel/shops_cubit.dart';
import 'package:dayaa_client/features/shops/repositories/shop_repository.dart';
import 'package:dayaa_client/features/shops/repositories/shop_repository_impl.dart';
import 'package:dayaa_client/features/shops/usecases/add_shop.dart';
import 'package:dayaa_client/features/shops/usecases/list_business_fields.dart';
import 'package:dayaa_client/features/shops/usecases/list_shops.dart';
import 'package:dayaa_client/features/shops/usecases/remove_shop.dart';
import 'package:dayaa_client/features/shops/usecases/update_shop.dart';
import 'package:dayaa_client/features/social_links/presentation/viewmodel/social_links_cubit.dart';
import 'package:dayaa_client/features/social_links/repositories/social_link_repository.dart';
import 'package:dayaa_client/features/social_links/repositories/social_link_repository_impl.dart';
import 'package:dayaa_client/features/social_links/usecases/list_social_links.dart';
import 'package:dayaa_client/features/social_links/usecases/save_social_links.dart';
import 'package:dayaa_client/features/splash/presentation/viewmodel/splash_cubit.dart';
import 'package:dayaa_client/features/support/presentation/viewmodel/attachment_files_cubit.dart';
import 'package:dayaa_client/features/support/presentation/viewmodel/open_thread.dart';
import 'package:dayaa_client/features/support/presentation/viewmodel/support_badge_feed.dart';
import 'package:dayaa_client/features/support/presentation/viewmodel/support_cubit.dart';
import 'package:dayaa_client/features/support/presentation/viewmodel/ticket_thread_cubit.dart';
import 'package:dayaa_client/features/support/repositories/support_repository.dart';
import 'package:dayaa_client/features/support/repositories/support_repository_impl.dart';
import 'package:dayaa_client/features/support/usecases/browse_tickets.dart';
import 'package:dayaa_client/features/support/usecases/download_attachment.dart';
import 'package:dayaa_client/features/support/usecases/find_attachment_on_phone.dart';
import 'package:dayaa_client/features/support/usecases/get_ticket.dart';
import 'package:dayaa_client/features/support/usecases/open_ticket.dart';
import 'package:dayaa_client/features/support/usecases/reply_to_ticket.dart';
import 'package:dayaa_client/features/support/usecases/watch_ticket_changes.dart';
import 'package:dayaa_client/features/tools/models/preview_mockup.dart';
import 'package:dayaa_client/features/tools/presentation/viewmodel/bag_preview_cubit.dart';
import 'package:dayaa_client/features/tools/presentation/viewmodel/preview_mockups_cubit.dart';
import 'package:dayaa_client/features/tools/presentation/viewmodel/qr_tool_cubit.dart';
import 'package:dayaa_client/features/tools/repositories/preview_mockup_repository.dart';
import 'package:dayaa_client/features/tools/repositories/preview_mockup_repository_impl.dart';
import 'package:dayaa_client/features/tools/usecases/generate_qr_code.dart';
import 'package:dayaa_client/features/tools/usecases/get_preview_mockups.dart';
import 'package:dayaa_client/features/tools/usecases/load_design_image.dart';
import 'package:dayaa_client/features/tools/usecases/load_mockup_image.dart';
import 'package:dayaa_client/features/tools/usecases/save_bag_preview_image.dart';
import 'package:dayaa_client/features/tools/usecases/save_qr_code_image.dart';
import 'package:dayaa_client/features/wallet/presentation/viewmodel/wallet_balance_cubit.dart';
import 'package:dayaa_client/features/wallet/presentation/viewmodel/wallet_entries_cubit.dart';
import 'package:dayaa_client/features/wallet/repositories/top_up_repository.dart';
import 'package:dayaa_client/features/wallet/repositories/wallet_repository.dart';
import 'package:dayaa_client/features/wallet/repositories/wallet_repository_impl.dart';
import 'package:dayaa_client/features/wallet/usecases/top_up_usecases.dart';
import 'package:dayaa_client/features/wallet/usecases/wallet_usecases.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt sl = GetIt.instance;

/// Wires the object graph. Nothing else in the app calls `GetIt.registerX`.
///
/// **Which registration to use.** The choice is not stylistic — it decides whether two screens
/// see the same data:
///
/// | Kind | Use for | Why |
/// |---|---|---|
/// | `registerSingleton` | things that must exist before `runApp` (Dio, prefs) | already built |
/// | `registerLazySingleton` | repositories, use cases, app-wide Cubits | built once, on first use |
/// | `registerFactory` | screen-scoped Cubits | a fresh one per screen, so a closed Cubit is never reused |
///
/// A screen-scoped Cubit registered as a singleton is the classic bug here: `close()` on the
/// first screen leaves every later one emitting into a dead stream.
///
/// **One `_registerX()` per feature**, called in [init] in the order the features were built.
/// The staff app's injector is what this grows into; keeping the shape from the first feature
/// means it never has to be reorganised.
abstract final class Injector {
  static bool _isInitialized = false;

  static Future<void> init({
    required Future<void> Function() onUnauthorized,
  }) async {
    if (_isInitialized) {
      debugPrint('⚠️ Injector already initialised — skipping');

      return;
    }

    // ── things the rest of the graph needs before it can be built ──────────────
    await AppConfig.load();

    final prefs = await SharedPreferences.getInstance();
    const secureStorage = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    );
    final tokens = TokenStorage(secureStorage);

    // Warms the in-memory cache so the first request and the first routing guard both have
    // the token without awaiting.
    await tokens.read();

    sl
      ..registerSingleton<SharedPreferences>(prefs)
      // Above the router like the basket, because a palette is the app's and not a screen's —
      // and eagerly, because `app.dart` reads it on the very first build.
      ..registerSingleton<ThemeModeCubit>(ThemeModeCubit(prefs))
      ..registerSingleton<TokenStorage>(tokens)
      ..registerSingleton<Dio>(
        DioClient.create(tokens: tokens, onUnauthorized: onUnauthorized),
      )
      // Getting files off the device. Registered here rather than in a feature block because
      // nothing about it is a feature's. Behind its interface so a widget test can substitute
      // one — both packages answer through a platform channel that does not exist under
      // `flutter_test`, so the real one would hang there.
      ..registerLazySingleton<AttachmentPicker>(AttachmentPickerImpl.new)
      // والعكس: وضعُ ملفٍّ على الهاتف حيث يجده صاحبه — «الصور» أو «التنزيلات» أو «الملفات».
      ..registerLazySingleton<DeviceSaver>(DeviceSaverImpl.new)
      // البثّ الحيّ. **واحدٌ للتطبيق كله**، لأنه يعدّ المستمعين على كل قناة: نسختان كانتا
      // ستفتحان مقبسين وتُدخلان القناة مرتين. ويفتح اتصاله مع أول مستمعٍ ويغلقه مع آخرهم.
      ..registerLazySingleton<RealtimeClient>(
        () => PusherRealtimeClient(
          endpoint: AppConfig.realtime,
          sign: apiChannelSigner(sl<Dio>(), RealtimeEndpoints.auth),
        ),
      );

    _registerPush();
    _registerAuth();
    _registerDesigns();
    _registerCatalog();
    _registerDelivery();
    _registerShops();
    _registerSocialLinks();
    _registerOrders();
    _registerBagPreview();
    _registerBillboards();
    _registerHome();
    _registerSupport();
    _registerTools();
    _registerWallet();

    _isInitialized = true;
  }

  /// الدفع (FCM): تسجيلُ هذا الهاتف لدى الخادم، والإشعارُ المضغوط.
  ///
  /// **[PushService] مفردةٌ واحدة للتطبيق**، لأنها تحمل اشتراكَي دورةِ التوكن والضغط، وتتذكّر
  /// آخرَ توكنٍ سُجّل ليُحرَّر هو عند الخروج — نسختان كانتا ستسجّلان بواحدةٍ وتحرّران بأخرى.
  ///
  /// **وFirebase قد لا تكون قامت**: `main` يبتلع فشلَ التهيئة، و`FirebaseMessaging.instance` يرمي
  /// حينها. فتُسأل `Firebase.apps` ساعةَ تُبنى الخدمة، وتُعطى null بدلها فتسكت كلُّ دوالّها.
  static void _registerPush() {
    sl
      ..registerLazySingleton<NotificationsRepository>(
        () => NotificationsRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton(() => RegisterDeviceToken(sl<NotificationsRepository>()))
      ..registerLazySingleton(() => ReleaseDeviceToken(sl<NotificationsRepository>()))
      ..registerLazySingleton<PushService>(() {
        final firebaseIsUp = Firebase.apps.isNotEmpty;

        return PushService(
          registerToken: sl<RegisterDeviceToken>(),
          releaseToken: sl<ReleaseDeviceToken>(),
          messaging: firebaseIsUp ? FirebaseMessaging.instance : null,
          openedApp: firebaseIsUp ? FirebaseMessaging.onMessageOpenedApp : null,
        );
      });
  }

  /// Signing in, and the session.
  ///
  /// **The two Cubits are factories, the rest are lazy singletons**, and the split is the table
  /// above applied: a repository and a use case are stateless and shared, while a Cubit belongs
  /// to one screen and is closed with it. Registering `LoginCubit` as a singleton is the classic
  /// bug — the second visit to the screen gets the one that was already closed, and every
  /// `emit` after that throws into a dead stream.
  static void _registerAuth() {
    sl
      ..registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(sl<Dio>(), sl<TokenStorage>(), sl<PushService>()),
      )
      ..registerLazySingleton(() => Login(sl<AuthRepository>()))
      ..registerLazySingleton(() => Register(sl<AuthRepository>()))
      ..registerLazySingleton(() => Logout(sl<AuthRepository>()))
      ..registerLazySingleton(() => GetCurrentCustomer(sl<AuthRepository>()))
      ..registerLazySingleton(() => HasStoredSession(sl<AuthRepository>()))
      // A singleton here would keep the answer of the first check for the life of the process —
      // exactly wrong for a screen whose whole job is to check again.
      ..registerFactory(
        () => SplashCubit(
          hasStoredSession: sl<HasStoredSession>(),
          getCurrentCustomer: sl<GetCurrentCustomer>(),
          logout: sl<Logout>(),
        ),
      )
      ..registerFactory(() => LoginCubit(login: sl<Login>()))
      ..registerFactory(() => RegisterCubit(register: sl<Register>()));
  }

  /// «تصاميمي» — the artwork a customer uploads once and points every order at.
  static void _registerDesigns() {
    sl
      ..registerLazySingleton<DesignRepository>(() => DesignRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton(() => ListDesigns(sl<DesignRepository>()))
      ..registerLazySingleton(() => UploadDesign(sl<DesignRepository>()))
      ..registerLazySingleton(() => RenameDesign(sl<DesignRepository>()))
      ..registerLazySingleton(() => ChooseDesignColors(sl<DesignRepository>()))
      ..registerLazySingleton(() => RemoveDesign(sl<DesignRepository>()))
      ..registerLazySingleton(() => SaveDesignToDevice(sl<DesignRepository>(), sl<DeviceSaver>()))
      ..registerFactory(
        () => DesignsCubit(
          list: sl<ListDesigns>(),
          upload: sl<UploadDesign>(),
          rename: sl<RenameDesign>(),
          chooseColors: sl<ChooseDesignColors>(),
          remove: sl<RemoveDesign>(),
        ),
      );
  }

  /// The catalogue.
  ///
  /// **`ProductDetailCubit` is a plain factory although it shows one product**, because the id
  /// arrives at `load()` rather than in the constructor — which keeps the same instance usable
  /// for a screen that switches product without being rebuilt.
  static void _registerCatalog() {
    sl
      ..registerLazySingleton<CatalogRepository>(() => CatalogRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton(() => BrowseProducts(sl<CatalogRepository>()))
      ..registerLazySingleton(() => GetProduct(sl<CatalogRepository>()))
      ..registerLazySingleton(() => ListCategories(sl<CatalogRepository>()))
      ..registerLazySingleton(() => QuotePrice(sl<CatalogRepository>()))
      ..registerFactory(
        () => ProductsCubit(
          browse: sl<BrowseProducts>(),
          categories: sl<ListCategories>(),
        ),
      )
      ..registerFactory(
        () => ProductDetailCubit(getProduct: sl<GetProduct>(), quote: sl<QuotePrice>()),
      );
  }

  /// Where an order can be sent. No Cubit of its own — the picker belongs to the order screen,
  /// which is the only place a destination is chosen.
  static void _registerDelivery() {
    sl
      ..registerLazySingleton<DeliveryRepository>(() => DeliveryRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton(() => ListCities(sl<DeliveryRepository>()));
  }

  /// «متاجري» — ومنها تختار السلة وجهة الطلبية.
  ///
  /// **`ShopFormCubit` بمُعامِل، والمُعامِل هو المتجر الذي يُعدَّل** أو `null` لمتجرٍ جديد: الفعل
  /// يُعرف عند البناء، فلا يوجد Cubit لا يدري أيضيف أم يعدّل.
  static void _registerShops() {
    sl
      ..registerLazySingleton<ShopRepository>(() => ShopRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton(() => ListShops(sl<ShopRepository>()))
      ..registerLazySingleton(() => AddShop(sl<ShopRepository>()))
      ..registerLazySingleton(() => UpdateShop(sl<ShopRepository>()))
      ..registerLazySingleton(() => RemoveShop(sl<ShopRepository>()))
      ..registerLazySingleton(() => ListBusinessFields(sl<ShopRepository>()))
      ..registerFactory(() => ShopsCubit(list: sl<ListShops>(), remove: sl<RemoveShop>()))
      ..registerFactoryParam<ShopFormCubit, Shop?, void>(
        (editing, _) => ShopFormCubit(
          cities: sl<ListCities>(),
          businessFields: sl<ListBusinessFields>(),
          add: sl<AddShop>(),
          update: sl<UpdateShop>(),
          editing: editing,
        ),
      );
  }

  /// «روابط التواصل» — تُفتح من «حسابي». الـ Cubit لكل شاشة، كـ«متاجري».
  static void _registerSocialLinks() {
    sl
      ..registerLazySingleton<SocialLinkRepository>(() => SocialLinkRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton(() => ListSocialLinks(sl<SocialLinkRepository>()))
      ..registerLazySingleton(() => SaveSocialLinks(sl<SocialLinkRepository>()))
      ..registerFactory(
        () => SocialLinksCubit(list: sl<ListSocialLinks>(), save: sl<SaveSocialLinks>()),
      );
  }

  /// «طلباتي», and placing one.
  ///
  /// **One `registerFactoryParam`, and the parameter is the reason for it**: an
  /// `OrderDetailCubit` is built *for* an order and needs a value at construction that `sl<T>()`
  /// cannot supply. The alternative — a nullable field set after construction — is a Cubit that
  /// can exist in a state where it does not know what it is showing.
  static void _registerOrders() {
    sl
      ..registerLazySingleton<OrderRepository>(() => OrderRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton(() => BrowseOrders(sl<OrderRepository>()))
      ..registerLazySingleton(() => ListActiveOrders(sl<OrderRepository>()))
      ..registerLazySingleton(() => GetOrder(sl<OrderRepository>()))
      ..registerLazySingleton(() => PlaceOrder(sl<OrderRepository>()))
      ..registerLazySingleton(() => QuoteBasket(sl<OrderRepository>()))
      // عربون طلبيةٍ قُبلت بعد المراجعة — ورقته تبني الـ Cubit الخاص بها.
      ..registerLazySingleton(() => ChooseOrderDeposit(sl<OrderRepository>()))
      ..registerLazySingleton<OrderNotesRepository>(() => OrderNotesRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton(() => ReadOrderNotes(sl<OrderNotesRepository>()))
      // **The one Cubit in this app that is a singleton, and the reason is that it outlives
      // every screen that touches it.** A basket held by the product screen empties the moment
      // that screen is popped, and «أضف إلى الطلبية» has to survive going back to the catalogue
      // and opening a second product — which is the whole point of having a basket. Not
      // persisted across launches: see the note on `CartCubit`.
      ..registerLazySingleton(CartCubit.new)
      // **A singleton beside the cart, and for a related reason.** The counts belong to the
      // session rather than to a screen: the home tile and anything badged later must read the
      // same number, and a factory would refetch on every rebuild and disagree with itself.
      ..registerLazySingleton<BadgeRepository>(() => BadgeRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton(() => GetBadges(sl<BadgeRepository>()))
      ..registerLazySingleton(() => BadgesCubit(getBadges: sl<GetBadges>()))
      ..registerFactory(() => OrdersCubit(browse: sl<BrowseOrders>()))
      ..registerFactoryParam<OrderDetailCubit, int, void>(
        (orderId, _) => OrderDetailCubit(orderId: orderId, get: sl<GetOrder>()),
      )
      ..registerFactoryParam<OrderNotesCubit, int, void>(
        (orderId, _) => OrderNotesCubit(orderId: orderId, read: sl<ReadOrderNotes>()),
      )
      // **No parameter any more.** It used to be built *for* a set of lines, because the only
      // way to this screen was one product pushing one of them. The lines are the basket's now,
      // and the basket is a singleton — so there is nothing left to pass, and one less way for
      // the screen and the basket to disagree about what is in the order.
      ..registerFactory(
        () => PlaceOrderCubit(
          cities: sl<ListCities>(),
          designs: sl<ListDesigns>(),
          // خطوة «بيانات الطلب» تُملأ من الحساب: متاجره، ورقم هاتفه.
          shops: sl<ListShops>(),
          customer: sl<GetCurrentCustomer>(),
          // التكلفة النهائية من الخادم، كلما تغيّرت السطور أو المدينة.
          quote: sl<QuoteBasket>(),
          place: sl<PlaceOrder>(),
          cart: sl<CartCubit>(),
          // خطوة «العربون»: رصيد المحفظة، وهل الشحن الإلكتروني مفعّل.
          walletBalance: sl<GetWalletBalance>(),
          topUpMethods: sl<GetTopUpMethods>(),
          // «ألوان الطباعة» لتصميمٍ مختار، من السلة نفسها (PRINT-COLORS.md §9).
          chooseColors: sl<ChooseDesignColors>(),
        ),
      );
  }

  /// «الأدوات».
  ///
  /// **The mockup image loader is a lazy singleton with a cache inside it**: switching items is
  /// what a customer does three times a minute while trying a logo on sizes, and downloading and
  /// decoding again on every tap is felt immediately. See `LoadMockupImage` for why nothing
  /// disposes the cached images.
  static void _registerBagPreview() {
    sl
      ..registerLazySingleton<LoadDesignImage>(LoadDesignImage.new)
      ..registerLazySingleton<PreviewMockupRepository>(() => PreviewMockupRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton<GetPreviewMockups>(
        () => GetPreviewMockups(sl<PreviewMockupRepository>()),
      )
      // Factory: the page owns its list and closes it on dispose.
      ..registerFactory<PreviewMockupsCubit>(() => PreviewMockupsCubit(sl<GetPreviewMockups>()))
      // Its Dio is a bare one — no interceptors, no base URL: the photo URL is absolute and may
      // be on S3, which rejects the app's `Authorization` header.
      ..registerLazySingleton<LoadMockupImage>(
        () => LoadMockupImage(
          Dio(
            BaseOptions(
              connectTimeout: AppConfig.connectTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
            ),
          ),
        ),
      )
      ..registerLazySingleton<SaveBagPreviewImage>(SaveBagPreviewImage.new)
      // Factory: this Cubit owns a decoded `ui.Image` and disposes it on close.
      ..registerFactoryParam<BagPreviewCubit, PreviewMockup, void>(
        (initial, _) => BagPreviewCubit(
          loadImage: sl<LoadDesignImage>(),
          loadMockup: sl<LoadMockupImage>(),
          initial: initial,
        ),
      );
  }

  /// The carousel on the home screen.
  static void _registerBillboards() {
    sl
      ..registerLazySingleton<BillboardRepository>(() => BillboardRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton(() => GetBillboards(sl<BillboardRepository>()))
      ..registerFactory(() => BillboardCubit(get: sl<GetBillboards>()));
  }

  /// قسم الرئيسية: «طلبياتي الجارية».
  ///
  /// **Cubit للشاشة، نسخةٌ جديدة مع كل رئيسية** (`registerFactory`)، وحالة استخدامه من ميزة
  /// الطلبيات، مسجّلةٌ هناك قبل هذا السطر.
  static void _registerHome() {
    sl.registerFactory(() => ActiveOrdersCubit(list: sl<ListActiveOrders>()));
  }

  /// Reaching a person.
  ///
  /// **[OpenThread] و[SupportBadgeFeed] وحيدان للتطبيق كله**: الأول يعرف أيُّ خيطٍ على الشاشة
  /// الآن، والثاني يرفع شارة «الدعم» حيّةً ما دام العميل داخلاً — ويُشغَّل مرةً في `main.dart`.
  static void _registerSupport() {
    sl
      ..registerLazySingleton<SupportRepository>(
        () => SupportRepositoryImpl(sl<Dio>(), sl<RealtimeClient>(), sl<TokenStorage>()),
      )
      ..registerLazySingleton(() => BrowseTickets(sl<SupportRepository>()))
      ..registerLazySingleton(() => GetTicket(sl<SupportRepository>()))
      ..registerLazySingleton(() => OpenTicket(sl<SupportRepository>()))
      ..registerLazySingleton(() => ReplyToTicket(sl<SupportRepository>()))
      ..registerLazySingleton(() => WatchTicketChanges(sl<SupportRepository>()))
      ..registerLazySingleton(OpenThread.new)
      ..registerLazySingleton(
        () => SupportBadgeFeed(
          watch: sl<WatchTicketChanges>(),
          badges: sl<BadgesCubit>(),
          openThread: sl<OpenThread>(),
          session: sl<TokenStorage>().revision,
          isSignedIn: () => sl<TokenStorage>().hasTokenInMemory,
        ),
      )
      ..registerFactory(
        () => SupportCubit(
          browse: sl<BrowseTickets>(),
          open: sl<OpenTicket>(),
          watch: sl<WatchTicketChanges>(),
        ),
      )
      ..registerFactoryParam<TicketThreadCubit, int, void>(
        (ticketId, _) => TicketThreadCubit(
          ticketId: ticketId,
          get: sl<GetTicket>(),
          reply: sl<ReplyToTicket>(),
          watch: sl<WatchTicketChanges>(),
          openThread: sl<OpenThread>(),
        ),
      )
      // ملفات المحادثة على الهاتف: أين يُحفظ ملفُّ رسالة، وتنزيله بتقدّمٍ يُرى ويُلغى.
      ..registerLazySingleton<AttachmentStore>(AttachmentStoreImpl.new)
      ..registerLazySingleton(() => FindAttachmentOnPhone(sl<AttachmentStore>()))
      ..registerLazySingleton(() => DownloadAttachment(sl<AttachmentStore>()))
      ..registerFactory(
        () => AttachmentFilesCubit(
          find: sl<FindAttachmentOnPhone>(),
          download: sl<DownloadAttachment>(),
        ),
      );
  }

  /// The QR tool.
  ///
  /// **Nothing here touches the network**, which is why there is no repository: encoding is a
  /// synchronous calculation and saving is a file write. It is the one feature in this app whose
  /// whole graph is two use cases.
  static void _registerTools() {
    sl
      ..registerLazySingleton(() => const GenerateQrCode())
      ..registerLazySingleton(() => const SaveQrCodeImage())
      ..registerFactory(() => QrToolCubit(generate: sl<GenerateQrCode>()));
  }

  /// «محفظتي» — Docs/payments/CUSTOMER-WALLET.md. الرصيد والدفع حالتا استخدامٍ يقرؤهما «حسابي»
  /// وشاشة الطلبية بلا Cubit، والمعاملاتُ Cubitٌ للشاشة.
  static void _registerWallet() {
    sl
      ..registerLazySingleton<WalletRepository>(() => WalletRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton(() => GetWalletBalance(sl<WalletRepository>()))
      ..registerLazySingleton(() => GetWalletEntries(sl<WalletRepository>()))
      ..registerLazySingleton(() => PayOrderFromWallet(sl<WalletRepository>()))
      ..registerFactory(() => WalletEntriesCubit(getEntries: sl<GetWalletEntries>()))
      // الرصيد في الشريط العلوي: مفرَدٌ كالسلة والشارات، تقرؤه الحبّة وتحدّثه الشاشات التي تعرفه.
      ..registerLazySingleton(() => WalletBalanceCubit(getBalance: sl<GetWalletBalance>()))
      // «اشحن محفظتك» عبر EzonePay — CUSTOMER-WALLET §٥. الـCubit تبنيه الصفحة بطلبيتها ومبلغها.
      ..registerLazySingleton<TopUpRepository>(() => TopUpRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton(() => GetTopUpMethods(sl<TopUpRepository>()))
      ..registerLazySingleton(() => QuoteTopUp(sl<TopUpRepository>()))
      ..registerLazySingleton(() => StartTopUp(sl<TopUpRepository>()))
      ..registerLazySingleton(() => ConfirmTopUpOtp(sl<TopUpRepository>()))
      ..registerLazySingleton(() => GetTopUpAttempt(sl<TopUpRepository>()));
  }

  /// Tests only. Never called by the running app.
  @visibleForTesting
  static Future<void> reset() async {
    await sl.reset();
    _isInitialized = false;
  }
}
