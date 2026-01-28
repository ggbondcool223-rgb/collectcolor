import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: Colors.grey[900],
              size: 24.sp,
            ),
            onPressed: () => Get.back(),
          ),
          title: Text(
            'Privacy Policy',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.grey[900],
              letterSpacing: 1,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacy Policy',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[900],
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Last Updated: January 1, 2024',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '1. Information Collection',
                'We collect the following types of information:\n\n'
                '• Information you actively provide: including username, avatar and other profile information\n'
                '• Device information: including device model, operating system version, unique device identifier, etc.\n'
                '• Usage information: including how you use our services, access time, page browsing history, etc.\n'
                '• Location information: with your authorization, we may collect your location information',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '2. Information Use',
                'We use the collected information for:\n\n'
                '• Providing, maintaining and improving our services\n'
                '• Processing your requests and transactions\n'
                '• Sending service notifications and updates\n'
                '• Conducting data analysis and research\n'
                '• Protecting our rights and property',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '3. Information Sharing',
                'We do not sell, trade or transfer your personal information to third parties, unless:\n\n'
                '• We have obtained your explicit consent\n'
                '• Required by laws and regulations\n'
                '• To protect our rights and property\n'
                '• Sharing with our service providers (they must comply with confidentiality obligations)',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '4. Data Security',
                'We take reasonable technical and administrative measures to protect your personal information, including:\n\n'
                '• Using encryption technology to protect data transmission\n'
                '• Limiting personnel who have access to personal information\n'
                '• Regularly reviewing and updating security measures\n'
                '• Establishing emergency response mechanisms',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '5. Your Rights',
                'You have the right to:\n\n'
                '• Access your personal information\n'
                '• Correct inaccurate personal information\n'
                '• Delete your personal information\n'
                '• Withdraw consent\n'
                '• File complaints and reports',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '6. Cookies and Similar Technologies',
                'We use cookies and similar technologies to:\n\n'
                '• Remember your preference settings\n'
                '• Analyze service usage\n'
                '• Provide personalized experience\n\n'
                'You can manage cookie preferences through browser settings.',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '7. Children\'s Privacy',
                'Our services are not directed to children under 13 years of age. If we discover that we have collected personal information from children, we will immediately delete it.',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '8. Privacy Policy Changes',
                'We may update this Privacy Policy from time to time. Significant changes will be notified to you through in-app notifications or other means.',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '9. Contact Us',
                'If you have any questions or comments about this Privacy Policy, please contact us through the in-app feedback function.',
              ),
              SizedBox(height: 32.h),
            ],
          ),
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

