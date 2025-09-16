import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:driver_app/app/routes/app_routes.dart';

class AuthController extends GetxController {
  final _storage = GetStorage();
  final _isLoading = false.obs;
  final _isLoggedIn = false.obs;
  final _obscurePassword = true.obs;

  bool get isLoading => _isLoading.value;
  bool get isLoggedIn => _isLoggedIn.value;
  bool get obscurePassword => _obscurePassword.value;

  void togglePasswordVisibility() {
    _obscurePassword.value = !_obscurePassword.value;
  }

  @override
  void onInit() {
    super.onInit();
    _checkLoginStatus();
  }

  void _checkLoginStatus() {
    _isLoggedIn.value = _storage.read('isLoggedIn') ?? false;
  }

  Future<void> login(String email, String password) async {
    try {
      _isLoading.value = true;
      
      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 2));
      
      // For demo purposes, accept any non-empty email and password
      if (email.isNotEmpty && password.isNotEmpty) {
        await _storage.write('isLoggedIn', true);
        _isLoggedIn.value = true;
        Get.offAllNamed(AppRoutes.home);
      } else {
        Get.snackbar('Error', 'Please enter valid credentials');
      }
    } catch (e) {
      Get.snackbar('Error', 'An error occurred during login');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _storage.remove('isLoggedIn');
    _isLoggedIn.value = false;
    Get.offAllNamed('/login');
  }
}

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController());
  }
}
