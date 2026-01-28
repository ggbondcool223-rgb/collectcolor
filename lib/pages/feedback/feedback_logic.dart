import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FeedbackLogic extends GetxController {
  final TextEditingController contentController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final RxString feedbackType = 'Feature Suggestion'.obs;

  void submitFeedback() {
    final content = contentController.text.trim();
    
    if (content.isEmpty) {
      Get.snackbar(
        'Tip',
        'Please enter feedback content',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.8),
        colorText: Colors.white,
      );
      return;
    }

    // 这里可以添加实际的提交逻辑，比如发送到服务器
    // 目前只是模拟提交
    Get.snackbar(
      'Submitted Successfully',
      'Thank you for your feedback, we will carefully consider your suggestions',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withOpacity(0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );

    contentController.clear();
    contactController.clear();
    feedbackType.value = 'Feature Suggestion';

    // 延迟返回
    Future.delayed(const Duration(milliseconds: 500), () {
      Get.back();
    });
  }

  @override
  void onClose() {
    contentController.dispose();
    contactController.dispose();
    super.onClose();
  }
}

