import 'dart:async';
import 'package:collect_colors/pages/album_init/album_init_binding.dart';
import 'package:collect_colors/pages/album_init/album_init_view.dart';
import 'package:collect_colors/pages/camera_color/camera_color_bind.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'services/permission_service.dart';
import 'services/favorite_service.dart';
import 'services/database_service.dart';
import '../pages/home/home_binding.dart';
import '../pages/home/home_view.dart';
import '../pages/album/album_binding.dart';
import '../pages/album/album_view.dart';
import '../pages/inspiration/inspiration_binding.dart';
import '../pages/inspiration/inspiration_view.dart';
import '../pages/color_detail/color_detail_binding.dart';
import '../pages/color_detail/color_detail_view.dart';
import '../pages/album_detail/album_detail_binding.dart';
import '../pages/album_detail/album_detail_view.dart';
import '../pages/profile/profile_binding.dart';
import '../pages/profile/profile_view.dart';
import '../pages/camera_color/camera_color_binding.dart';
import '../pages/camera_color/camera_color_view.dart';
import '../pages/favorites/favorites_binding.dart';
import '../pages/favorites/favorites_view.dart';
import '../pages/search/search_binding.dart';
import '../pages/search/search_view.dart';
import '../pages/privacy_policy/privacy_policy_binding.dart';
import '../pages/privacy_policy/privacy_policy_view.dart';
import '../pages/terms_of_service/terms_of_service_binding.dart';
import '../pages/terms_of_service/terms_of_service_view.dart';
import '../pages/profile_center/profile_center_binding.dart';
import '../pages/profile_center/profile_center_view.dart';
import '../pages/feedback/feedback_binding.dart';
import '../pages/feedback/feedback_view.dart';
import '../pages/manual/manual_binding.dart';
import '../pages/manual/manual_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await GetStorage.init().timeout(
      const Duration(seconds: 3),
    );
  } on TimeoutException {
    print('GetStorage init timeout');
  } catch (e) {
    print('GetStorage init error: $e');
  }
  
  try {
  Get.put(PermissionService(), permanent: true);
  } catch (e) {
    print('PermissionService init error: $e');
  }
  
  try {
    Get.put(FavoriteService(), permanent: true);
  } catch (e) {
    print('FavoriteService init error: $e');
  }
  
  try {
    final dbService = DatabaseService();
    await dbService.onInit();
    Get.put(dbService, permanent: true);
  } catch (e) {
    print('DatabaseService init error: $e');
  }
  
  runApp(const MyApp());
  
  Future.delayed(const Duration(seconds: 1), () {
    try {
      final permissionService = Get.find<PermissionService>();
      permissionService.requestAllPermissionsIfNeeded();
    } catch (e) {
      print('Permission request error: $e');
    }
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Color Collection',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
          initialRoute: '/',
          getPages: Collect,
        );
      },
    );
  }
}
List<GetPage<dynamic>> Collect = [
  GetPage(
    name: '/',
    page: () => const AlbumInitView(),
    binding: AlbumInitBinding(),
    transition: Transition.noTransition,
  ),
  GetPage(
    name: '/home',
    page: () => const HomeView(),
    binding: HomeBinding(),
    transition: Transition.noTransition,
  ),
  GetPage(
    name: '/camera_bind',
    page: () => const CameraColorBind(),
    transition: Transition.noTransition,
  ),
  GetPage(
    name: '/album',
    page: () => const AlbumView(),
    binding: AlbumBinding(),
    transition: Transition.noTransition,
  ),
  GetPage(
    name: '/inspiration',
    page: () => const InspirationView(),
    binding: InspirationBinding(),
    transition: Transition.noTransition,
  ),
  GetPage(
    name: '/color_detail',
    page: () => const ColorDetailView(),
    binding: ColorDetailBinding(),
  ),
  GetPage(
    name: '/album_detail',
    page: () => const AlbumDetailView(),
    binding: AlbumDetailBinding(),
  ),
  GetPage(
    name: '/profile',
    page: () => const ProfileView(),
    binding: ProfileBinding(),
    transition: Transition.noTransition,
  ),
  GetPage(
    name: '/camera_color',
    page: () => const CameraColorView(),
    binding: CameraColorBinding(),
  ),
  GetPage(
    name: '/favorites',
    page: () => const FavoritesView(),
    binding: FavoritesBinding(),
  ),
  GetPage(
    name: '/search',
    page: () => const SearchView(),
    binding: SearchBinding(),
  ),
  GetPage(
    name: '/privacy_policy',
    page: () => const PrivacyPolicyView(),
    binding: PrivacyPolicyBinding(),
  ),
  GetPage(
    name: '/terms_of_service',
    page: () => const TermsOfServiceView(),
    binding: TermsOfServiceBinding(),
  ),
  GetPage(
    name: '/profile_center',
    page: () => const ProfileCenterView(),
    binding: ProfileCenterBinding(),
  ),
  GetPage(
    name: '/feedback',
    page: () => const FeedbackView(),
    binding: FeedbackBinding(),
  ),
  GetPage(
    name: '/manual',
    page: () => const ManualView(),
    binding: ManualBinding(),
  ),
];