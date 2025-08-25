import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:newapp/core/const/app_url.dart';
import 'package:newapp/features/products/data/details_models.dart';

class ProductDetailsController extends GetxController {
  final isLoading = false.obs;
  ProductDetails? productDetails;

  Future<void> getProductDetails(int productId) async {
    try {
      debugPrint(" Starting to fetch product details for ID: $productId");
      isLoading.value = true;
      update();

      final url = "${AppUrl.productDetails}/$productId";
      debugPrint("API URL: $url");

      final response = await http.get(Uri.parse(url));
      debugPrint("Response status code: ${response.statusCode}");

      if (response.statusCode == 200) {
        productDetails = productDetailsFromJson(response.body);
        debugPrint("Product details parsed: ${productDetails?.title}");
      } else {
        debugPrint(
          "Failed to fetch product details. Status: ${response.statusCode}",
        );
        Get.snackbar(
          'Error',
          'Failed to load product details. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      
      Get.snackbar('Error', 'An error occurred: $e');
    } finally {
      isLoading.value = false;
      update();
      
    }
  }
}
