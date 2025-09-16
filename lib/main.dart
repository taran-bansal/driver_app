import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:driver_app/app/routes/app_pages.dart';
import 'package:driver_app/app/utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  
  // Check if user is already logged in
  final box = GetStorage();
  final isLoggedIn = box.read('isLoggedIn') ?? false;
  
  // Set initial route based on login status
  if (isLoggedIn) {
    await GetStorage().write('isLoggedIn', false); // Force logout for now
  }
  
  runApp(const MyApp());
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
          title: 'Food Delivery Driver',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          initialRoute: AppPages.initial,
          defaultTransition: Transition.fade,
          getPages: AppPages.routes,
        );
      },
    );
  }
}
