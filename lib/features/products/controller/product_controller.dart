import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:newapp/core/const/app_url.dart';
import 'package:newapp/features/products/data/products.dart';

class ProductController extends GetxController {
  final isLoading = false.obs;
  final productList = <Product>[].obs;

  @override
  void onInit() {
    super.onInit();
    getallProduct();
  }

  Future<void> getallProduct() async {
    try {
      isLoading.value = true;
      update();

      final response = await http.get(Uri.parse(AppUrl.allProduct));
      if (response.statusCode == 200) {
        final productData = productDataFromJson(response.body);
        productList.assignAll(productData.products);
      } else {
        Get.snackbar('Error', 'Failed to load products');
      }
    } catch (e) {
      debugPrint(e.toString());
      Get.snackbar('Error', 'An error occurred');
    } finally {
      isLoading.value = false;
      update();
    }
  }
}
