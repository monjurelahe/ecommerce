import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:newapp/features/products/data/cart_model.dart.dart';

class CartController extends GetxController {
  Rx<AddCart> cart = AddCart(
    id: 0,
    products: [],
    total: 0.0,
    discountedTotal: 0,
    userId: 1,
    totalProducts: 0,
    totalQuantity: 0,
  ).obs;
  RxBool isLoading = false.obs;
  RxList<Product> localCart = <Product>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchCartData();
  }

  Future<void> fetchCartData() async {
    debugPrint("🛒 Fetching cart data...");
    isLoading.value = true;
    try {
      final response = await http.get(
        Uri.parse('https://dummyjson.com/carts/1'),
      );
      debugPrint("🌐 Cart API Response: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        cart.value = AddCart.fromJson(data);
        debugPrint(
          "✅ Cart data loaded: ${cart.value.products.length} products",
        );
      } else {
        debugPrint("❌ Failed to load cart: ${response.statusCode}");
        Get.snackbar('Error', 'Failed to load cart');
      }
    } catch (e) {
      debugPrint('💥 Error fetching cart data: $e');
      Get.snackbar('Error', 'Network error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void addToCartLocal(
    int productId,
    String title,
    double price,
    String thumbnail,
  ) {
    debugPrint("🛒 Adding to local cart: $title (ID: $productId)");
    debugPrint("🔍 Controller instance: ${this.hashCode}");
    debugPrint("📦 Current cart size before adding: ${localCart.length}");

    final existingIndex = localCart.indexWhere((item) => item.id == productId);

    if (existingIndex >= 0) {
      // Update quantity if product exists
      localCart[existingIndex] = Product(
        id: productId,
        title: title,
        price: price,
        quantity: localCart[existingIndex].quantity + 1,
        total: price * (localCart[existingIndex].quantity + 1),
        discountPercentage: 0.0,
        discountedPrice: price.toInt(),
        thumbnail: thumbnail,
      );
      debugPrint(
        "📦 Updated existing product quantity: ${localCart[existingIndex].quantity}",
      );
    } else {
      // Add new product
      localCart.add(
        Product(
          id: productId,
          title: title,
          price: price,
          quantity: 1,
          total: price,
          discountPercentage: 0.0,
          discountedPrice: price.toInt(),
          thumbnail: thumbnail,
        ),
      );
      debugPrint("✅ Added new product to cart");
    }

    debugPrint("📦 Cart size after adding: ${localCart.length}");
    debugPrint("📝 Cart contents:");
    for (int i = 0; i < localCart.length; i++) {
      debugPrint(
        "   $i: ${localCart[i].title} (Qty: ${localCart[i].quantity})",
      );
    }

    Get.snackbar(
      'Success',
      '$title added to cart!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> addToCart(int productId, int quantity) async {
    debugPrint(
      "🛒 Adding product to cart via API: ID $productId, Quantity: $quantity",
    );
    isLoading.value = true;

    try {
      final response = await http.post(
        Uri.parse('https://dummyjson.com/carts/add'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': 1,
          'products': [
            {'id': productId, 'quantity': quantity},
          ],
        }),
      );

      debugPrint("📡 Add to cart API response: ${response.statusCode}");
      debugPrint("📄 Response body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint("✅ Product added to cart successfully");
        await fetchCartData(); // Refresh cart data
        Get.snackbar(
          'Success',
          'Product added to cart!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        debugPrint("❌ Failed to add product to cart: ${response.statusCode}");
        Get.snackbar(
          'Error',
          'Failed to add product to cart (${response.statusCode})',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Network error: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  int get totalItems => localCart.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice => localCart.fold(0.0, (sum, item) => sum + item.total);

  // Remove product from cart
  void removeFromCart(int productId) {
    debugPrint("🗑️ Removing product from cart: ID $productId");
    localCart.removeWhere((item) => item.id == productId);
    Get.snackbar(
      'Removed',
      'Product removed from cart',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      duration: const Duration(seconds: 1),
    );
  }

  // Increase quantity
  void increaseQuantity(int productId) {
    debugPrint("➕ Increasing quantity for product: ID $productId");
    final index = localCart.indexWhere((item) => item.id == productId);
    if (index >= 0) {
      final product = localCart[index];
      localCart[index] = Product(
        id: product.id,
        title: product.title,
        price: product.price,
        quantity: product.quantity + 1,
        total: product.price * (product.quantity + 1),
        discountPercentage: product.discountPercentage,
        discountedPrice: product.discountedPrice,
        thumbnail: product.thumbnail,
      );
    }
  }

  // Decrease quantity
  void decreaseQuantity(int productId) {
    debugPrint("➖ Decreasing quantity for product: ID $productId");
    final index = localCart.indexWhere((item) => item.id == productId);
    if (index >= 0) {
      final product = localCart[index];
      if (product.quantity > 1) {
        localCart[index] = Product(
          id: product.id,
          title: product.title,
          price: product.price,
          quantity: product.quantity - 1,
          total: product.price * (product.quantity - 1),
          discountPercentage: product.discountPercentage,
          discountedPrice: product.discountedPrice,
          thumbnail: product.thumbnail,
        );
      } else {
        // Remove if quantity becomes 0
        removeFromCart(productId);
      }
    }
  }

  // Clear entire cart
  void clearCart() {
    debugPrint("🧹 Clearing entire cart");
    localCart.clear();
    Get.snackbar(
      'Cart Cleared',
      'All items removed from cart',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  // Test method to add a dummy product
  void addTestProduct() {
    debugPrint("🧪 Adding test product to cart");
    addToCartLocal(
      999,
      "Test Product",
      29.99,
      "https://via.placeholder.com/150",
    );
  }
}
