import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher_string.dart';

import 'models/order_model.dart';

class HomeController extends GetxController {
  final _currentOrder = Rx<Order?>(null);
  final _currentPosition = Rx<Position?>(null);
  final _isLoading = false.obs;
  final _error = RxString('');
  final _distanceToRestaurant = Rx<double?>(null);
  final _distanceToCustomer = Rx<double?>(null);
  StreamSubscription<Position>? _locationSubscription;
  Order? get currentOrder => _currentOrder.value;
  Position? get currentPosition => _currentPosition.value;
  bool get isLoading => _isLoading.value;
  String? get error => _error.value;
  double? get distanceToRestaurant => _distanceToRestaurant.value;
  double? get distanceToCustomer => _distanceToCustomer.value;

  @override
  void onInit() {
    super.onInit();
    loadOrder();
    _startLocationUpdates();
  }

  @override
  void onClose() {
    _locationSubscription?.cancel();
    super.onClose();
  }
  
  Future<void> logout() async {
    await GetStorage().remove('isLoggedIn');
    Get.offAllNamed('/login');
  }

  Future<void> loadOrder() async {
    try {
      _isLoading.value = true;
      // Simulate API call to get the current order
      await Future.delayed(const Duration(seconds: 1));
      _currentOrder.value = Order.sample();
    } catch (e) {
      _error.value = 'Failed to load order';
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _startLocationUpdates() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _error.value = 'Location services are disabled';
        return;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _error.value = 'Location permissions are denied';
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _error.value = 'Location permissions are permanently denied';
        return;
      }

      // Start listening to location updates
      _locationSubscription = Geolocator.getPositionStream().listen((position) {
        _currentPosition.value = position;
        _updateDistances(position);

        // Update current location in the order
        if (_currentOrder.value != null) {
          _currentOrder.value!.updateLocation(position.latitude, position.longitude);
        }
      });
    } catch (e) {
      _error.value = 'Error getting location: ${e.toString()}';
    }
  }

  void _updateDistances(Position position) {
    if (_currentOrder.value == null) return;

    final order = _currentOrder.value!;
    
    // Calculate distance to restaurant
    _distanceToRestaurant.value = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      order.restaurantLat,
      order.restaurantLng,
    );

    // Calculate distance to customer
    _distanceToCustomer.value = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      order.customerLat,
      order.customerLng,
    );
  }

  Future<void> navigateToLocation(double lat, double lng) async {
    final googleMapsUrl = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving';
    
    if (await canLaunchUrlString(googleMapsUrl)) {
      await launchUrlString(googleMapsUrl);
    } else {
      Get.snackbar('Error', 'Could not launch Google Maps');
    }
  }

  Future<void> updateOrderStatus(OrderStatus newStatus) async {
    if (_currentOrder.value == null) return;

    try {
      _isLoading.value = true;
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      
      _currentOrder.value?.status = newStatus;
      
// In your snackbar:
      Get.snackbar('Success', 'Order status updated to ${newStatus.toString().split('.').last}');    } catch (e) {
      Get.snackbar('Error', 'Failed to update order status');
    } finally {
      _isLoading.value = false;
    }
  }
}

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
  }
}
