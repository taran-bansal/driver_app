import 'package:driver_app/app/modules/auth/auth_controller.dart';
import 'package:driver_app/app/modules/auth/auth_screen.dart';
import 'package:driver_app/app/modules/home/home_controller.dart';
import 'package:driver_app/app/modules/home/home_screen.dart';
import 'package:driver_app/app/routes/app_routes.dart';
import 'package:get/get.dart';

import '../modules/order/order_screen.dart';
import '../modules/order/order_binding.dart';

class AppPages {
  AppPages._();

  static const String initial = AppRoutes.login;

  static final List<GetPage> routes = [
    // Auth Routes
    GetPage(
      name: AppRoutes.login,
      page: () => const AuthScreen(),
      binding: AuthBinding(),
    ),
    
    // Home/Dashboard Routes
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
    ),
    
    // Order Routes
    GetPage(
      name: AppRoutes.orderDetails,
      page: () => const OrderScreen(),
      binding: OrderBinding(),
    ),
  ];
}
