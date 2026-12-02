import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../widget/AppImage/app_image.dart';
import 'Controller/splash_screen_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashScreenController>(
      init: SplashScreenController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.white,
            child: Obx(
              () => Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32.w),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOut,
                    opacity: controller.animation.value,
                    child: AnimatedScale(
                      scale: controller.animation.value,
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutBack,
                      child: AppImage(
                        path: "assets/images/app_icon.png",
                        width: 280.w,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}