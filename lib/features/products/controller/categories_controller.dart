import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:newapp/core/const/app_url.dart';
import 'package:newapp/features/products/data/categories_models.dart';

class ProductCategoryController extends GetxController {
  final isLoading = false.obs;
  final productCat = <ProductCategories>[].obs;

  @override
  void onInit() {
    super.onInit();
    getcategoryProduct();
  }

  Future<void> getcategoryProduct() async {
    try {
      isLoading.value = true;
      update();

      final response = await http.get(Uri.parse(AppUrl.allCategory));
      if (response.statusCode == 200) {
        //final productCatData = productDataFromJson(response.body);
        //productCat.assignAll(productCatData.products);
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
