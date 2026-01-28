import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'favorites_logic.dart';
import '../inspiration/inspiration_model.dart';
import '../color_detail/color_detail_model.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Get.find<FavoritesLogic>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: _buildAppBar(context),
        body: _buildPaletteList(context, logic),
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
              Colors.red.shade50,
            ],
          ),
        ),
      ),
        leading: IconButton(
        icon: Icon(
          Icons.arrow_back,
          color: Colors.grey[900],
          size: 24.sp,
        ),
          onPressed: () => Get.back(),
        ),
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.favorite,
            color: Colors.red.shade600,
            size: 22.sp,
          ),
          SizedBox(width: 8.w),
          Text(
            'My Favorites',
          style: TextStyle(
              fontSize: 20.sp,
            fontWeight: FontWeight.bold,
              color: Colors.grey[900],
              letterSpacing: 1,
          ),
        ),
        ],
      ),
    );
  }

  Widget _buildPaletteList(BuildContext context, FavoritesLogic logic) {
    return Obx(() {
        if (logic.isLoading.value) {
        return Center(
          child: CircularProgressIndicator(
            color: Colors.red.shade600,
          ),
        );
        }

        if (logic.favorites.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
              Container(
                padding: EdgeInsets.all(32.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.1),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.favorite_border,
                  size: 64.sp,
                  color: Colors.red.shade300,
                ),
              ),
              SizedBox(height: 32.h),
                Text(
                'No Favorites',
                  style: TextStyle(
                  fontSize: 20.sp,
                  color: Colors.grey[800],
                  fontWeight: FontWeight.bold,
                  ),
                ),
              SizedBox(height: 12.h),
                Text(
                'Start favoriting your favorite color cards',
                  style: TextStyle(
                  fontSize: 15.sp,
                  color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 500));
            logic.refreshFavorites();
          },
        color: Colors.red.shade600,
        child: GridView.builder(
            padding: EdgeInsets.all(16.w),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16.w,
            mainAxisSpacing: 16.h,
            childAspectRatio: 0.8,
          ),
            itemCount: logic.favorites.length,
          cacheExtent: 500,
          addAutomaticKeepAlives: true,
          addRepaintBoundaries: true,
            itemBuilder: (context, index) {
              final colorDetail = logic.favorites[index];
            final palette = _convertToInspirationPalette(colorDetail);
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 300 + (index * 50)),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Opacity(
                    opacity: value,
                    child: child,
                  ),
                );
              },
              child: _FavoritePaletteCard(
                  palette: palette,
                colorDetail: colorDetail,
                onTap: () => logic.navigateToColorDetail(colorDetail),
                ),
              );
            },
          ),
        );
    });
  }

  InspirationPalette _convertToInspirationPalette(ColorDetail colorDetail) {
    final colors = colorDetail.colors;
    final topBarColor = colors.isNotEmpty ? colors[0].mainColor : 0xFFFFFFFF;
    final backgroundColor = colors.length > 1 ? colors[1].mainColor : topBarColor;
    final accentColor = colors.length > 2 ? colors[2].mainColor : topBarColor;
    final lineColors = colors.length >= 4 
        ? colors.sublist(3).map((c) => c.mainColor).toList()
        : colors.length >= 3
            ? [colors[2].mainColor]
            : [topBarColor, topBarColor];

    return InspirationPalette(
      id: colorDetail.id,
      title: colorDetail.name,
      description: '收藏的色卡',
      topBarColor: topBarColor,
      backgroundColor: backgroundColor,
      accentColor: accentColor,
      lineColors: lineColors.length >= 2 ? lineColors.take(2).toList() : [topBarColor, topBarColor],
    );
  }
}

class _FavoritePaletteCard extends StatelessWidget {
  final InspirationPalette palette;
  final ColorDetail colorDetail;
  final VoidCallback onTap;

  const _FavoritePaletteCard({
    required this.palette,
    required this.colorDetail,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
              spreadRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 8.h,
                width: double.infinity,
                color: Color(palette.topBarColor),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      padding: EdgeInsets.all(14.w),
                      color: Color(palette.backgroundColor),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Icon(
                                Icons.format_quote,
                                color: Color(palette.accentColor),
                                size: 22.sp,
                              ),
                              SizedBox(height: 6.h),
                              Container(
                                width: 2.5.w,
                                height: 32.h,
                                decoration: BoxDecoration(
                                  color: Color(palette.accentColor),
                                  borderRadius: BorderRadius.circular(1.5.r),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: palette.lineColors.map((color) {
                                return Container(
                                  margin: EdgeInsets.only(bottom: 5.h),
                                  height: 2.5.h,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Color(color),
                                    borderRadius: BorderRadius.circular(2.r),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.6),
                              Colors.black.withOpacity(0.85),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              palette.title,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              palette.description,
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: Colors.white.withOpacity(0.95),
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

