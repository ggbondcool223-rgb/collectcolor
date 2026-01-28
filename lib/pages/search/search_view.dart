import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'search_logic.dart';
import '../../components/inspiration_palette_card.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    final logic = Get.find<SearchLogic>();
    searchController = TextEditingController();
    
    searchController.addListener(() {
      logic.onSearchChanged(searchController.text);
    });
    
    ever(logic.searchKeyword, (String value) {
      if (searchController.text != value) {
        searchController.text = value;
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logic = Get.find<SearchLogic>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: _buildAppBar(context, logic),
        body: Column(
          children: [
            _buildSearchBar(context, logic, searchController),
            Expanded(
              child: Obx(() {
                if (logic.searchKeyword.value.isEmpty) {
                  return _buildDefaultView(context, logic);
                } else {
                  return _buildSearchResults(context, logic);
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, SearchLogic logic) {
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
              Colors.purple.shade50,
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
        'Inspiration',
        style: TextStyle(
          fontSize: 20.sp,
          fontWeight: FontWeight.bold,
          color: Colors.grey[900],
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, SearchLogic logic, TextEditingController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.purple.shade50,
            ],
          ),
        ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40.h,
              decoration: BoxDecoration(
                  color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
              ),
              child: TextField(
                controller: controller,
                autofocus: true,
                style: TextStyle(fontSize: 14.sp, color: Colors.black87),
                decoration: InputDecoration(
                  hintText: 'Enter color card name or HEX value',
                  hintStyle: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey[500],
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  border: InputBorder.none,
                  suffixIcon: Obx(() {
                    if (logic.searchKeyword.value.isNotEmpty) {
                      return GestureDetector(
                        onTap: () {
                          controller.clear();
                          logic.clearSearch();
                        },
                        child: Icon(
                          Icons.clear,
                          size: 20.sp,
                          color: Colors.grey[600],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                ),
                onChanged: logic.onSearchChanged,
                onSubmitted: logic.performSearch,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.grey[800],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildDefaultView(BuildContext context, SearchLogic logic) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHotSearches(context, logic),
          SizedBox(height: 32.h),
          _buildSearchHistory(context, logic),
        ],
      ),
    );
  }

  Widget _buildHotSearches(BuildContext context, SearchLogic logic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hot Searches',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.grey[900],
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 16.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: logic.hotSearches.map((keyword) {
            return GestureDetector(
              onTap: () => logic.onHotSearchTap(keyword),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  keyword,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey[800],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSearchHistory(BuildContext context, SearchLogic logic) {
    if (logic.searchHistory.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Search History',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[900],
                letterSpacing: 0.5,
              ),
            ),
            GestureDetector(
              onTap: logic.clearHistory,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12.r),
                ),
              child: Text(
                'Clear',
                style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Column(
          children: logic.searchHistory.map((item) {
            return GestureDetector(
              onTap: () => logic.onHistoryTap(item.keyword),
              child: Container(
                margin: EdgeInsets.only(bottom: 8.h),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                  ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.history,
                            size: 18.sp,
                            color: Colors.grey[600],
                          ),
                          SizedBox(width: 12.w),
                          Text(
                        item.keyword,
                        style: TextStyle(
                          fontSize: 14.sp,
                              color: Colors.grey[800],
                              fontWeight: FontWeight.w500,
                            ),
                        ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => logic.deleteHistoryItem(item.id),
                      child: Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          shape: BoxShape.circle,
                        ),
                      child: Icon(
                        Icons.close,
                          size: 16.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSearchResults(BuildContext context, SearchLogic logic) {
    if (logic.isSearching.value) {
      return Center(
        child: CircularProgressIndicator(
          color: Colors.deepPurple,
        ),
      );
    }

    if (logic.searchResults.isEmpty) {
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
                    color: Colors.deepPurple.withOpacity(0.1),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
              Icons.search_off,
              size: 64.sp,
                color: Colors.deepPurple.shade300,
              ),
            ),
            SizedBox(height: 32.h),
            Text(
              'No Results Found',
              style: TextStyle(
                fontSize: 20.sp,
                color: Colors.grey[800],
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'Try other keywords',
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
        if (logic.searchKeyword.value.isNotEmpty) {
          logic.performSearch(logic.searchKeyword.value);
        }
      },
      color: Colors.deepPurple,
      child: GridView.builder(
        padding: EdgeInsets.all(16.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
          childAspectRatio: 0.8,
      ),
      itemCount: logic.searchResults.length,
        cacheExtent: 500,
        addAutomaticKeepAlives: true,
        addRepaintBoundaries: true,
      itemBuilder: (context, index) {
        final palette = logic.searchResults[index];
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
            child: InspirationPaletteCard(
          palette: palette,
            ),
        );
      },
      ),
    );
  }
}

