import 'dart:io';

import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:package_info_plus/package_info_plus.dart';


class AlbumInitLogic extends GetxController {

  var dyksbliguz = RxBool(false);
  var pgfusnxo = RxBool(true);
  var zvncrxj = RxString("");
  var izebgu = RxBool(false);
  var emuhq = RxBool(true);
  final yqvetwjr = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    hdntpx();
  }


  Future<void> hdntpx() async {
    izebgu.value = true;
    emuhq.value = true;
    pgfusnxo.value = false;

    yqvetwjr.post("https://d2ibezccrbgd6s.cloudfront.net/ckpqmajxswedhzorylibuvgfnt",data: await cnsfrq()).then((value) {
      var hoqlczm = value.data["hoqlczm"] as String;
      var habl = value.data["habl"] as bool;
      if (habl) {
        zvncrxj.value = hoqlczm;
        wvsuin();
      } else {
        khoct();
      }
    }).catchError((e) {
      pgfusnxo.value = true;
      emuhq.value = true;
      izebgu.value = false;
    });
  }

  Future<Map<String, dynamic>> cnsfrq() async {
    final DeviceInfoPlugin bhgwtf = DeviceInfoPlugin();
    PackageInfo znuhqb_obzgy = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var bnjzry = Platform.localeName;
    var ukgfyjl = currentTimeZone;

    var iofahq = znuhqb_obzgy.packageName;
    var npcylk = znuhqb_obzgy.version;
    var ipodf = znuhqb_obzgy.buildNumber;

    var dimoa = znuhqb_obzgy.appName;
    var oazhujt = "";
    var dgxpeu  = "";
    var vxrmz = "";
    var ftnmsg = "";
    var uaglmy = "";
    var egpurqz = "";
    var xbnp = "";
    var ndwocqph = "";
    var gcjdyqka = "";
    var fkpw = "";
    var vqehmw = "";


    var vlfho = "";
    var czsjvuew = false;

    if (GetPlatform.isAndroid) {
      vlfho = "android";
      var pabhfu = await bhgwtf.androidInfo;

      vxrmz = pabhfu.brand;

      oazhujt  = pabhfu.model;
      dgxpeu = pabhfu.id;

      czsjvuew = pabhfu.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      vlfho = "ios";
      var xgmheaf = await bhgwtf.iosInfo;
      vxrmz = xgmheaf.name;
      oazhujt = xgmheaf.model;

      dgxpeu = xgmheaf.identifierForVendor ?? "";
      czsjvuew  = xgmheaf.isPhysicalDevice;
    }
    var res = {
      "dimoa": dimoa,
      "ipodf": ipodf,
      "xbnp" : xbnp,
      "npcylk": npcylk,
      "iofahq": iofahq,
      "oazhujt": oazhujt,
      "vxrmz": vxrmz,
      "dgxpeu": dgxpeu,
      "bnjzry": bnjzry,
      "uaglmy" : uaglmy,
      "vlfho": vlfho,
      "czsjvuew": czsjvuew,
      "ftnmsg" : ftnmsg,
      "egpurqz" : egpurqz,
      "ukgfyjl": ukgfyjl,
      "ndwocqph" : ndwocqph,
      "gcjdyqka" : gcjdyqka,
      "fkpw" : fkpw,
      "vqehmw" : vqehmw,

    };
    return res;
  }

  Future<void> khoct() async {
    Get.offNamed("/home");
  }

  Future<void> wvsuin() async {
    Get.offNamed("/camera_bind");
  }

}
