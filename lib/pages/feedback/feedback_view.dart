import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'feedback_logic.dart';

class FeedbackView extends StatelessWidget {
  const FeedbackView({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Get.find<FeedbackLogic>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: _buildAppBar(context),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              _buildSection(
                'Feedback Type',
                _buildFeedbackTypeSection(context, logic),
              ),
              SizedBox(height: 24.h),
              _buildSection(
                'Feedback Content',
                _buildContentSection(context, logic),
              ),
              SizedBox(height: 24.h),
              _buildSection(
                'Contact Information (Optional)',
                _buildContactSection(context, logic),
              ),
              SizedBox(height: 32.h),
              _buildSubmitButton(context, logic),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.grey.shade50,
            ],
          ),
        ),
      ),
      leading: IconButton(
        onPressed: () => Get.back(),
        icon: Icon(
          Icons.arrow_back,
          color: Colors.grey[900],
          size: 24.sp,
        ),
      ),
      centerTitle: true,
      title: Text(
        'Feedback',
        style: TextStyle(
          fontSize: 20.sp,
          fontWeight: FontWeight.bold,
          color: Colors.grey[900],
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: Colors.grey[900],
          ),
        ),
        SizedBox(height: 12.h),
        content,
      ],
    );
  }

  Widget _buildFeedbackTypeSection(BuildContext context, FeedbackLogic logic) {
    return Obx(() => Wrap(
      spacing: 12.w,
      runSpacing: 12.h,
      children: [
        _buildTypeChip(
          'Feature Suggestion',
          logic.feedbackType.value == 'Feature Suggestion',
          () => logic.feedbackType.value = 'Feature Suggestion',
        ),
        _buildTypeChip(
          'Bug Report',
          logic.feedbackType.value == 'Bug Report',
          () => logic.feedbackType.value = 'Bug Report',
        ),
        _buildTypeChip(
          'UI Improvement',
          logic.feedbackType.value == 'UI Improvement',
          () => logic.feedbackType.value = 'UI Improvement',
        ),
        _buildTypeChip(
          'Other',
          logic.feedbackType.value == 'Other',
          () => logic.feedbackType.value = 'Other',
        ),
      ],
    ));
  }

  Widget _buildTypeChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade600 : Colors.grey[100],
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? Colors.blue.shade600 : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: isSelected ? Colors.white : Colors.grey[800],
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildContentSection(BuildContext context, FeedbackLogic logic) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: TextField(
        controller: logic.contentController,
        decoration: InputDecoration(
          hintText: 'Please enter your feedback...',
          hintStyle: TextStyle(
            fontSize: 14.sp,
            color: Colors.grey[500],
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16.w),
        ),
        maxLines: 8,
        style: TextStyle(fontSize: 14.sp),
      ),
    );
  }

  Widget _buildContactSection(BuildContext context, FeedbackLogic logic) {
    return Column(
      children: [
        TextField(
          controller: logic.contactController,
          decoration: InputDecoration(
            hintText: 'Please enter your contact information (Email/QQ/WeChat, etc.)',
            hintStyle: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[500],
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          ),
          style: TextStyle(fontSize: 14.sp),
        ),
        SizedBox(height: 12.h),
        Text(
          'Leaving contact information helps us communicate with you better',
          style: TextStyle(
            fontSize: 12.sp,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context, FeedbackLogic logic) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => logic.submitFeedback(),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade600,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: Text(
          'Submit Feedback',
          style: TextStyle(
            fontSize: 18.sp,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

