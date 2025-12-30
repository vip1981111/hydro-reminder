import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';

class PurchaseService {
  static final PurchaseService _instance = PurchaseService._internal();
  factory PurchaseService() => _instance;
  PurchaseService._internal();

  final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  static const String _productId = 'hydro_reminder_pro';
  static const Set<String> _productIds = {_productId};

  bool _isAvailable = false;
  bool _isPremium = false;
  List<ProductDetails> _products = [];
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  final StreamController<bool> _premiumStatusController =
      StreamController<bool>.broadcast();

  bool get isPremium => _isPremium;
  bool get isAvailable => _isAvailable;
  List<ProductDetails> get products => _products;
  Stream<bool> get premiumStatusStream => _premiumStatusController.stream;

  ProductDetails? get proProduct {
    try {
      return _products.firstWhere((p) => p.id == _productId);
    } catch (_) {
      return null;
    }
  }

  Future<void> init() async {
    _isAvailable = await _inAppPurchase.isAvailable();

    if (!_isAvailable) {
      return;
    }

    // Listen to purchase updates
    final Stream<List<PurchaseDetails>> purchaseUpdated =
        _inAppPurchase.purchaseStream;
    _subscription = purchaseUpdated.listen(
      _onPurchaseUpdate,
      onDone: _onPurchaseDone,
      onError: _onPurchaseError,
    );

    // Load products
    await _loadProducts();
  }

  Future<void> _loadProducts() async {
    final ProductDetailsResponse response =
        await _inAppPurchase.queryProductDetails(_productIds);

    if (response.notFoundIDs.isNotEmpty) {
      // Some products were not found
    }

    _products = response.productDetails;
  }

  void _onPurchaseUpdate(List<PurchaseDetails> purchaseDetailsList) {
    for (var purchaseDetails in purchaseDetailsList) {
      _handlePurchase(purchaseDetails);
    }
  }

  Future<void> _handlePurchase(PurchaseDetails purchaseDetails) async {
    if (purchaseDetails.status == PurchaseStatus.pending) {
      // Show pending UI
    } else {
      if (purchaseDetails.status == PurchaseStatus.error) {
        // Handle error
      } else if (purchaseDetails.status == PurchaseStatus.purchased ||
                 purchaseDetails.status == PurchaseStatus.restored) {
        // Verify purchase and deliver product
        final valid = await _verifyPurchase(purchaseDetails);
        if (valid) {
          _deliverProduct(purchaseDetails);
        }
      }

      if (purchaseDetails.pendingCompletePurchase) {
        await _inAppPurchase.completePurchase(purchaseDetails);
      }
    }
  }

  Future<bool> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    // In production, verify with your backend server
    // For now, we trust the purchase
    return purchaseDetails.productID == _productId;
  }

  void _deliverProduct(PurchaseDetails purchaseDetails) {
    if (purchaseDetails.productID == _productId) {
      _isPremium = true;
      _premiumStatusController.add(true);
    }
  }

  void _onPurchaseDone() {
    _subscription?.cancel();
  }

  void _onPurchaseError(Object error) {
    // Handle error
  }

  Future<bool> purchasePro() async {
    if (!_isAvailable) return false;

    final product = proProduct;
    if (product == null) {
      await _loadProducts();
      final reloadedProduct = proProduct;
      if (reloadedProduct == null) return false;

      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: reloadedProduct,
      );
      return _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
    }

    final PurchaseParam purchaseParam = PurchaseParam(
      productDetails: product,
    );

    return _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> restorePurchases() async {
    if (!_isAvailable) return;
    await _inAppPurchase.restorePurchases();
  }

  void setPremiumStatus(bool value) {
    _isPremium = value;
    _premiumStatusController.add(value);
  }

  void dispose() {
    _subscription?.cancel();
    _premiumStatusController.close();
  }
}
