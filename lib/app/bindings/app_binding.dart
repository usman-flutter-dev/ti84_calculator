import 'package:get/get.dart';
import '../controllers/calculator_controller.dart';
import '../controllers/settings_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    // permanent: true — never disposed while app is alive
    Get.put<SettingsController>(SettingsController(), permanent: true);
    Get.put<CalculatorController>(CalculatorController(), permanent: true);
  }
}
