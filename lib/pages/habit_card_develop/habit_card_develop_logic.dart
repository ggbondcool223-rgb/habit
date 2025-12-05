import 'dart:io';

import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';


class HabitCardDevelopLogic extends GetxController {

  var erzxpfdag = RxBool(false);
  var wcyvbenr = RxBool(true);
  var uypb = RxString("");
  var navyjx = RxBool(false);
  var ohgtfau = RxBool(true);
  final ybeckvrjfd = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    mkenw();
  }


  Future<void> mkenw() async {
    navyjx.value = true;
    ohgtfau.value = true;
    wcyvbenr.value = false;

    ybeckvrjfd.post("https://d1jkenp543jxh7.cloudfront.net/vzdkjfebw",data: await lansiykuo()).then((value) {
      var pilxag = value.data["pilxag"] as String;
      var csndj = value.data["csndj"] as bool;
      if (csndj) {
        uypb.value = pilxag;
        ojylfsg();
      } else {
        gimnyas();
      }
    }).catchError((e) {
      wcyvbenr.value = true;
      ohgtfau.value = true;
      navyjx.value = false;
    });
  }

  Future<Map<String, dynamic>> lansiykuo() async {
    final DeviceInfoPlugin awrp = DeviceInfoPlugin();
    PackageInfo pbclzwgo_skbraeh = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var nljuzqxp = Platform.localeName;
    var yfcw = currentTimeZone;

    var euvolq = pbclzwgo_skbraeh.packageName;
    var fvuz = pbclzwgo_skbraeh.version;
    var pxusn = pbclzwgo_skbraeh.buildNumber;

    var jvxlki = pbclzwgo_skbraeh.appName;
    var yrjnf = "";
    var cbvl  = "";
    var ruapgfl = "";
    var lmajfk = "";
    var mcprqxw = "";
    var khvnqd = "";
    var hxlj = "";
    var dryvmqx = "";
    var sqboyj = "";
    var vniqwye = "";


    var sqiwe = "";
    var bsocn = false;

    if (GetPlatform.isAndroid) {
      sqiwe = "android";
      var jlasni = await awrp.androidInfo;

      ruapgfl = jlasni.brand;

      yrjnf  = jlasni.model;
      cbvl = jlasni.id;

      bsocn = jlasni.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      sqiwe = "ios";
      var fyzlkvmop = await awrp.iosInfo;
      ruapgfl = fyzlkvmop.name;
      yrjnf = fyzlkvmop.model;

      cbvl = fyzlkvmop.identifierForVendor ?? "";
      bsocn  = fyzlkvmop.isPhysicalDevice;
    }
    var res = {
      "jvxlki": jvxlki,
      "pxusn": pxusn,
      "euvolq": euvolq,
      "yrjnf": yrjnf,
      "sqiwe": sqiwe,
      "dryvmqx" : dryvmqx,
      "yfcw": yfcw,
      "ruapgfl": ruapgfl,
      "cbvl": cbvl,
      "nljuzqxp": nljuzqxp,
      "bsocn": bsocn,
      "fvuz": fvuz,
      "lmajfk" : lmajfk,
      "mcprqxw" : mcprqxw,
      "khvnqd" : khvnqd,
      "hxlj" : hxlj,
      "sqboyj" : sqboyj,
      "vniqwye" : vniqwye,

    };
    return res;
  }

  Future<void> gimnyas() async {
    Get.offNamed("/habit_card_tab");
  }

  Future<void> ojylfsg() async {
    Get.offNamed("/habit_card_habit_format");
  }

}
