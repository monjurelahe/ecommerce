import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:newapp/features/products/data/details_models.dart';
import 'package:newapp/features/products/presentation/screen/cart_screen.dart';
import 'package:shimmer/shimmer.dart';
import 'package:newapp/features/products/controller/details_controller.dart';
import 'package:newapp/features/products/controller/cart_controller.dart';

class ProductDetailsScreen extends StatelessWidget {
  ProductDetailsScreen({super.key});

  final ProductDetailsController controller =
      Get.find<ProductDetailsController>();
  final CartController cartController = Get.put(CartController());

  @override
  Widget build(BuildContext context) {
    debugPrint("Building ProductDetailsScreen");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Product Details"),
        actions: [
          Obx(
            () => Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () {
                    Get.to(() => CartScreen());
                  },
                ),
                if (cartController.totalItems > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${cartController.totalItems}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: GetBuilder<ProductDetailsController>(
        builder: (_) {
          if (controller.isLoading.value) {
            return _buildShimmer();
          }

          if (controller.productDetails == null) {
            debugPrint("❌ No product details available");
            return const Center(child: Text("No product details available"));
          }

          final ProductDetails product = controller.productDetails!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Image.network(
                    product.thumbnail,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, _) =>
                        const Icon(Icons.broken_image, size: 100),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  product.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text("Price: \$${product.price}"),
                const SizedBox(height: 4),
                Text("Rating: ${product.rating} ⭐"),
                const SizedBox(height: 4),
                Text("Brand: ${product.brand}"),
                const SizedBox(height: 4),
                Text("Category: ${product.category}"),
                const SizedBox(height: 16),
                Text(product.description, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 32),
                // Add to Cart Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      debugPrint(
                        "🛒 Adding product to cart: ${product.title} (ID: ${product.id})",
                      );
                      debugPrint(
                        "🔍 CartController instance: ${cartController.hashCode}",
                      );
                      debugPrint(
                        "📦 Cart size before: ${cartController.localCart.length}",
                      );

                      // Use local cart method for better reliability
                      cartController.addToCartLocal(
                        product.id,
                        product.title,
                        product.price,
                        product.thumbnail,
                      );

                      debugPrint(
                        "📦 Cart size after: ${cartController.localCart.length}",
                      );
                    },
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: const Text(
                      "Add to Cart",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildShimmer() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 200,
              width: double.infinity,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(height: 20, width: 200, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(height: 16, width: 100, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 80,
              width: double.infinity,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
