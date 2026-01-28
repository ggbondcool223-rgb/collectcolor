#!/bin/bash

echo "=========================================="
echo "真机配置检查工具"
echo "=========================================="
echo ""

# 1. 检查Flutter环境
echo "1. 检查Flutter环境..."
flutter --version | head -n 1
if [ $? -eq 0 ]; then
    echo "✓ Flutter环境正常"
else
    echo "✗ Flutter环境异常"
    exit 1
fi
echo ""

# 2. 检查设备连接
echo "2. 检查设备连接..."
echo "正在扫描设备..."
flutter devices
echo ""

# 3. 检查iOS配置
echo "3. 检查iOS配置..."
if [ -f "ios/Runner/Info.plist" ]; then
    echo "✓ Info.plist文件存在"
    
    # 检查相机权限
    if grep -q "NSCameraUsageDescription" ios/Runner/Info.plist; then
        echo "✓ 相机权限配置存在"
    else
        echo "✗ 缺少相机权限配置 (NSCameraUsageDescription)"
    fi
    
    # 检查相册权限
    if grep -q "NSPhotoLibraryUsageDescription" ios/Runner/Info.plist; then
        echo "✓ 相册读取权限配置存在"
    else
        echo "✗ 缺少相册读取权限配置 (NSPhotoLibraryUsageDescription)"
    fi
    
    # 检查相册写入权限
    if grep -q "NSPhotoLibraryAddUsageDescription" ios/Runner/Info.plist; then
        echo "✓ 相册写入权限配置存在"
    else
        echo "✗ 缺少相册写入权限配置 (NSPhotoLibraryAddUsageDescription)"
    fi
else
    echo "✗ Info.plist文件不存在"
fi
echo ""

# 4. 检查Pod依赖
echo "4. 检查iOS Pod依赖..."
if [ -d "ios/Pods" ]; then
    echo "✓ Pods目录存在"
    if [ -f "ios/Podfile.lock" ]; then
        echo "✓ Podfile.lock存在"
    else
        echo "⚠ Podfile.lock不存在，可能需要运行 pod install"
    fi
else
    echo "⚠ Pods目录不存在，需要运行 pod install"
fi
echo ""

# 5. 检查Flutter依赖
echo "5. 检查Flutter依赖..."
if [ -f "pubspec.lock" ]; then
    echo "✓ pubspec.lock存在"
else
    echo "⚠ pubspec.lock不存在，需要运行 flutter pub get"
fi
echo ""

# 6. 检查关键依赖包
echo "6. 检查关键依赖包..."
required_packages=("camera" "permission_handler" "photo_manager" "get_storage" "screenshot" "image_gallery_saver" "image" "image_picker")
for package in "${required_packages[@]}"; do
    if grep -q "$package:" pubspec.yaml; then
        echo "✓ $package 已配置"
    else
        echo "✗ $package 未配置"
    fi
done
echo ""

# 7. 检查项目配置
echo "7. 检查项目配置..."
if [ -f "lib/main.dart" ]; then
    echo "✓ main.dart存在"
else
    echo "✗ main.dart不存在"
fi

if [ -f "lib/router/collect_colors_index.dart" ]; then
    echo "✓ 路由配置存在"
else
    echo "✗ 路由配置不存在"
fi
echo ""

# 8. 尝试构建检查
echo "8. 执行构建检查..."
echo "正在检查项目是否可以正常构建..."
flutter analyze --no-fatal-infos lib/ 2>&1 | head -n 20
echo ""

echo "=========================================="
echo "检查完成！"
echo "=========================================="
echo ""
echo "如果发现问题，请："
echo "1. 运行 'flutter clean' 清理项目"
echo "2. 运行 'flutter pub get' 获取依赖"
echo "3. 运行 'cd ios && pod install && cd ..' 安装iOS依赖"
echo "4. 确保设备已连接并信任电脑"
echo "5. 运行 'flutter run -d <设备ID>' 运行应用"

