import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ManualView extends StatelessWidget {
  const ManualView({super.key});

  @override
  Widget build(BuildContext context) {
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
                '1. Feature Introduction',
                'Color Assistant is a professional color extraction and management tool that helps you:\n\n'
                '• Extract colors from images\n'
                '• Create and manage exclusive color cards\n'
                '• Browse and favorite inspiration color cards\n'
                '• Use camera for real-time color picking',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '2. Album Color Picking',
                'In the Album page:\n\n'
                '• Tap image card to enter image color picking page\n'
                '• Drag circles on the image to select colors\n'
                '• View extracted color values\n'
                '• Tap "Publish" to publish color card to Inspiration page',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '3. Camera Color Picking',
                'Tap camera icon in Inspiration page:\n\n'
                '• Open camera for real-time preview\n'
                '• Tap positions on screen to extract colors\n'
                '• Save extracted color schemes',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '4. Exclusive Color Cards',
                'In the Exclusive page:\n\n'
                '• View your created exclusive color cards\n'
                '• Tap color card to view details\n'
                '• Edit and share color cards',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '5. Inspiration Color Cards',
                'In the Inspiration page:\n\n'
                '• Browse community shared color cards\n'
                '• Tap color card to view details\n'
                '• Favorite color cards you like\n'
                '• Search color cards',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '6. My Favorites',
                'In the My Favorites page:\n\n'
                '• View all favorited color cards\n'
                '• Tap color card to view details\n'
                '• Unfavorite color cards',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '7. Profile Center',
                'In the Profile Center:\n\n'
                '• Set avatar and nickname\n'
                '• Edit personal description\n'
                '• View user manual\n'
                '• Submit feedback and suggestions',
              ),
              SizedBox(height: 32.h),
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
        'User Manual',
        style: TextStyle(
          fontSize: 20.sp,
          fontWeight: FontWeight.bold,
          color: Colors.grey[900],
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.grey[900],
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          content,
          style: TextStyle(
            fontSize: 15.sp,
            color: Colors.grey[700],
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

