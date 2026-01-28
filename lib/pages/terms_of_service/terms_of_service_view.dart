import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class TermsOfServiceView extends StatelessWidget {
  const TermsOfServiceView({super.key});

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
            'Terms of Service',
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
                'Terms of Service',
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
                '1. Acceptance of Terms',
                'By accessing and using this application, you agree to comply with these Terms of Service. If you do not agree to these terms, please do not use this service.',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '2. Service Description',
                'This application provides color scheme generation, color extraction, color card management and other functions. We reserve the right to modify, suspend or terminate the service at any time without prior notice.',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '3. User Accounts',
                'Using certain features may require creating an account. You are responsible for:\n\n'
                '• Providing accurate and complete information\n'
                '• Maintaining the security of account information\n'
                '• Being responsible for all activities under your account\n'
                '• Immediately notifying us of any unauthorized use',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '4. User Conduct',
                'You agree not to:\n\n'
                '• Violate any applicable laws and regulations\n'
                '• Infringe on others\' intellectual property rights\n'
                '• Upload malware or viruses\n'
                '• Interfere with or disrupt the normal operation of the service\n'
                '• Unauthorized access to other users\' accounts\n'
                '• Engage in any fraudulent or misleading activities',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '5. Intellectual Property',
                'This application and all its content (including but not limited to text, graphics, logos, icons, images, audio, software) are protected by intellectual property laws. You may not copy, modify, distribute or use this content without our explicit written permission.',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '6. User Content',
                'You retain ownership of the content you upload or create. By uploading content, you grant us a non-exclusive license to use, copy, modify, distribute and publicly display this content.',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '7. Disclaimer',
                'This service is provided "as is" without any express or implied warranties. We do not guarantee:\n\n'
                '• The service will meet your specific needs\n'
                '• The service will be uninterrupted, timely, secure or error-free\n'
                '• Results obtained through the service will be accurate or reliable',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '8. Limitation of Liability',
                'To the maximum extent permitted by law, we are not liable for any direct, indirect, incidental, special or consequential damages arising from the use or inability to use this service.',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '9. Service Termination',
                'We reserve the right to terminate or suspend your account and access to the service at any time without prior notice, for reasons including but not limited to violation of these Terms of Service.',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '10. Modification of Terms',
                'We reserve the right to modify these Terms of Service at any time. Significant changes will be notified to you through in-app notifications or other means. Continued use of the service indicates your acceptance of the modified terms.',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '11. Applicable Law',
                'These Terms of Service are governed by relevant laws and regulations. Any disputes should be resolved through friendly negotiation.',
              ),
              SizedBox(height: 24.h),
              _buildSection(
                '12. Contact Us',
                'If you have any questions about these Terms of Service, please contact us through the in-app feedback function.',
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

