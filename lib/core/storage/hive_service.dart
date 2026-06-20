import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

class HiveService {
  HiveService._();

  static Future<void> init() async {
    await Hive.initFlutter();
  }

  static Future<void> openBoxes() async {
    await Hive.openBox(AppConstants.cartBox);
    await Hive.openBox(AppConstants.themeBox);
    await Hive.openBox(AppConstants.wishlistBox);
  }

  static Box get cartBox => Hive.box(AppConstants.cartBox);
  static Box get themeBox => Hive.box(AppConstants.themeBox);
  static Box get wishlistBox => Hive.box(AppConstants.wishlistBox);
}
