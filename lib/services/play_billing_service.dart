import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:in_app_purchase/in_app_purchase.dart';
import '../utils/io_compat.dart';

/// Build-time flag: pass `--dart-define=PLAY_STORE_BUILD=true` when compiling
/// the Google Play Store `.aab`.
/// - When `true`: uses Google Play Billing (`in_app_purchase`) and hides all
///   external ABA KHQR / Telegram payment buttons to comply 100% with Google Play policy.
/// - When `false` (default): Direct APK / Netlify Web App keeps ABA KHQR + Telegram.
const bool kIsPlayStoreBuild = bool.fromEnvironment(
  'PLAY_STORE_BUILD',
  defaultValue: false,
);

/// Google Play Console Non-Consumable In-App Product IDs:
/// Create these exact 3 one-time products in Google Play Console -> Monetize -> In-app products.
const String kPlayProductStandard = 'eg11_standard_unlock';
const String kPlayProductPro = 'eg11_pro_unlock';
const String kPlayProductStandardToPro = 'eg11_standard_to_pro_upgrade';

const Set<String> kAllPlayProductIds = <String>{
  kPlayProductStandard,
  kPlayProductPro,
  kPlayProductStandardToPro,
};

/// Lightweight singleton wrapper around Google Play Billing (`in_app_purchase`).
/// No-op on Web, Windows, and non-Play-Store builds.
class PlayBillingService {
  PlayBillingService._();
  static final PlayBillingService instance = PlayBillingService._();

  bool _initialized = false;
  bool _available = false;
  final Map<String, ProductDetails> _products = <String, ProductDetails>{};
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  void Function()? _onStandardGranted;
  void Function()? _onProGranted;
  void Function(String message)? _onError;

  bool get isSupportedPlatform =>
      kIsPlayStoreBuild && !kIsWeb && Platform.isAndroid;

  bool get isAvailable => _available;

  ProductDetails? productFor(String id) => _products[id];

  String displayPrice(String productId, String fallback) {
    return _products[productId]?.price ?? fallback;
  }

  Future<void> initialize({
    required void Function() onStandardGranted,
    required void Function() onProGranted,
    void Function(String message)? onError,
  }) async {
    _onStandardGranted = onStandardGranted;
    _onProGranted = onProGranted;
    _onError = onError;

    if (!isSupportedPlatform) return;
    if (_initialized) return;
    _initialized = true;

    try {
      final iap = InAppPurchase.instance;
      _available = await iap.isAvailable();
      if (!_available) return;

      _subscription = iap.purchaseStream.listen(
        _handlePurchaseUpdates,
        onError: (Object err) {
          _onError?.call('Google Play Billing error: $err');
        },
      );

      await refreshProducts();
    } catch (e) {
      _available = false;
      _onError?.call('Could not initialize Google Play Billing: $e');
    }
  }

  Future<void> refreshProducts() async {
    if (!isSupportedPlatform || !_available) return;
    try {
      final response =
          await InAppPurchase.instance.queryProductDetails(kAllPlayProductIds);
      for (final p in response.productDetails) {
        _products[p.id] = p;
      }
    } catch (_) {}
  }

  Future<String?> buyProduct(String productId) async {
    if (!isSupportedPlatform) {
      return 'Google Play Billing is only active in the Google Play Store build.';
    }
    if (!_available) {
      return 'Google Play Store is not available on this device.';
    }
    if (!_products.containsKey(productId)) {
      await refreshProducts();
    }
    final product = _products[productId];
    if (product == null) {
      return 'Product "$productId" is not active in Google Play Console yet.';
    }
    try {
      final param = PurchaseParam(productDetails: product);
      final started =
          await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
      if (!started) {
        return 'Could not start Google Play purchase flow.';
      }
      return null;
    } catch (e) {
      return 'Purchase failed: $e';
    }
  }

  Future<void> restorePurchases() async {
    if (!isSupportedPlatform || !_available) return;
    try {
      await InAppPurchase.instance.restorePurchases();
    } catch (e) {
      _onError?.call('Restore failed: $e');
    }
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> updates) async {
    for (final purchase in updates) {
      if (purchase.status == PurchaseStatus.error) {
        _onError?.call(
          purchase.error?.message ?? 'Google Play purchase failed.',
        );
      } else if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        if (purchase.productID == kPlayProductStandard) {
          _onStandardGranted?.call();
        } else if (purchase.productID == kPlayProductPro ||
            purchase.productID == kPlayProductStandardToPro) {
          _onProGranted?.call();
        }
      }
      if (purchase.pendingCompletePurchase) {
        try {
          await InAppPurchase.instance.completePurchase(purchase);
        } catch (_) {}
      }
    }
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    _initialized = false;
  }
}
