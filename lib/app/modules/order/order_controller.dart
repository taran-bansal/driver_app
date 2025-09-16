import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../home/models/order_model.dart';

// Time interval for location checks (10 seconds)
const _locationCheckInterval = Duration(seconds: 10);

class OrderController extends GetxController {
  // Reactive state variables
  final Rx<Order?> _currentOrder = Rx<Order?>(null);
  final Rx<Position?> _currentPosition = Rx<Position?>(null);
  final RxInt _positionUpdateCount = 0.obs;
  final RxBool _isLoading = false.obs;
  final RxString _error = ''.obs;
  StreamSubscription<Position>? _locationSubscription;

  // Timer for periodic location checks
  Timer? _locationCheckTimer;
  
  // Getters
  Order? get currentOrder => _currentOrder.value;
  Position? get currentPosition => _currentPosition.value;
  bool get isLoading => _isLoading.value;
  String? get error => _error.value.isEmpty ? null : _error.value;

  // Update order status
  Future<void> updateOrderStatus(OrderStatus newStatus) async {
    if (_currentOrder.value == null) return;
    
    try {
      _isLoading.value = true;
      // In a real app, you would make an API call here to update the order status
      await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
      
      // Update the order status locally
      final updatedOrder = _currentOrder.value!.copyWith(status: newStatus);
      _currentOrder.value = updatedOrder;
      
      // Show success message
      Get.snackbar(
        'Status Updated',
        'Order status updated to: ${newStatus.toString().split('.').last}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
      
      // If order is delivered, navigate back to home after a delay
      if (newStatus == OrderStatus.delivered) {
        await Future.delayed(const Duration(seconds: 2));
        Get.until((route) => route.isFirst);
      }
    } catch (e) {
      _error.value = 'Failed to update order status: $e';
      Get.snackbar(
        'Error',
        _error.value,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } finally {
      _isLoading.value = false;
    }
  }
  
  // Computed properties for UI state
  bool get canStartTrip => _currentOrder.value?.status == OrderStatus.assigned;
  bool get canArriveAtRestaurant => _currentOrder.value?.status == OrderStatus.started && _isNearRestaurant();
  bool get canPickUp => _currentOrder.value?.status == OrderStatus.arrivedAtRestaurant;
  bool get canArriveAtCustomer => _currentOrder.value?.status == OrderStatus.pickedUp && _isNearCustomer();
  bool get canDeliver => _currentOrder.value?.status == OrderStatus.arrivedAtCustomer;

  // Distance helpers
  double? get distanceToRestaurant {
    if (_currentPosition.value == null || _currentOrder.value == null) return null;
    return Geolocator.distanceBetween(
      _currentPosition.value!.latitude,
      _currentPosition.value!.longitude,
      _currentOrder.value!.restaurantLat,
      _currentOrder.value!.restaurantLng,
    );
  }

  double? get distanceToCustomer {
    if (_currentPosition.value == null || _currentOrder.value == null) return null;
    return Geolocator.distanceBetween(
      _currentPosition.value!.latitude,
      _currentPosition.value!.longitude,
      _currentOrder.value!.customerLat,
      _currentOrder.value!.customerLng,
    );
  }

  @override
  void onInit() {
    super.onInit();
    loadOrder();
    _startLocationUpdates();
    _startPeriodicLocationChecks();
  }

  @override
  void onClose() {
    _locationSubscription?.cancel();
    _locationCheckTimer?.cancel();
    super.onClose();
  }

  Future<void> loadOrder() async {
    try {
      _isLoading.value = true;
      _error.value = '';

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      // Create a mock order for testing
      final order = Order.mock();
      _currentOrder.value = order;

      // Start location updates
      await _requestLocationPermission();
    } catch (e) {
      _error.value = 'Failed to load order: $e';
      Get.snackbar('Error', _error.value);
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> _requestLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _error.value = 'Location services are disabled.';
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _error.value = 'Location permissions are denied';
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _error.value = 'Location permissions are permanently denied, we cannot request permissions.';
      return false;
    }

    return true;
  }

  void _startLocationUpdates() {
    _locationSubscription?.cancel();
    _locationSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
      ),
    ).listen(
      (Position position) {
        _currentPosition.value = position;
        _positionUpdateCount.value++;
        if (_positionUpdateCount.value % 10 == 0) {
          _sendLocationToServer(position);
        }

        // Update order with current location
        _handleNewPosition(position);
        
        // Update current location in the order
        if (_currentOrder.value != null) {
          _currentOrder.value!.updateLocation(position.latitude, position.longitude);
        }
      },
      onError: (e) {
        _error.value = 'Error getting location: $e';
      },
    );
  }
  
  void _startPeriodicLocationChecks() {
    // Cancel any existing timer
    _locationCheckTimer?.cancel();
    
    // Start a new timer that checks location every 10 seconds
    _locationCheckTimer = Timer.periodic(_locationCheckInterval, (_) {
      _checkProximityAndUpdateStatus();
    });
  }
  
  Future<void> _checkProximityAndUpdateStatus() async {
    if (_currentOrder.value == null || _currentPosition.value == null) return;

    final order = _currentOrder.value!;

    // Check if near restaurant
    if (order.status == OrderStatus.started) {
      final isNearRestaurant = order.isNearLocation(order.restaurantLat, order.restaurantLng);
      if (isNearRestaurant) {
        await updateOrderStatus(OrderStatus.arrivedAtRestaurant);
        return; // Wait for next check for pickup
      }
    }

    // Check if near customer (only after pickup)
    if (order.status == OrderStatus.pickedUp) {
      final isNearCustomer = order.isNearLocation(order.customerLat, order.customerLng);
      if (isNearCustomer) {
        await updateOrderStatus(OrderStatus.arrivedAtCustomer);
      }
    }
  }

  void _handleNewPosition(Position position) {
    if (_currentOrder.value != null) {
      _currentOrder.value!.updateLocation(position.latitude, position.longitude);
      _currentOrder.refresh(); // Notify listeners of the update
    }
  }

  bool _isNearRestaurant() {
    if (_currentOrder.value == null || _currentPosition.value == null) return false;

    final distance = Geolocator.distanceBetween(
      _currentPosition.value!.latitude,
      _currentPosition.value!.longitude,
      _currentOrder.value!.restaurantLat,
      _currentOrder.value!.restaurantLng,
    );

    return distance <= 100; // Within 100 meters
  }

  bool _isNearCustomer() {
    if (_currentOrder.value == null || _currentPosition.value == null) return false;

    final distance = Geolocator.distanceBetween(
      _currentPosition.value!.latitude,
      _currentPosition.value!.longitude,
      _currentOrder.value!.customerLat,
      _currentOrder.value!.customerLng,
    );

    return distance <= 100; // Within 100 meters
  }

  void _sendLocationToServer(Position position) {
    // In a real app, you would make an API call here
    debugPrint('Location updated: ${position.latitude}, ${position.longitude}');
  }

  Future<void> startTrip() async {
    if (_currentOrder.value == null || _currentOrder.value?.status != OrderStatus.assigned) return;

    try {
      _isLoading.value = true;
      _currentOrder.value = _currentOrder.value!.copyWith(
        status: OrderStatus.started,
      );

      await Future.delayed(const Duration(seconds: 1));
      Get.snackbar('Success', 'Trip started!');
    } catch (e) {
      _error.value = 'Failed to start trip: ${e.toString()}';
      Get.snackbar('Error', _error.value);
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> arriveAtRestaurant() async {
    if (_currentOrder.value == null || _currentOrder.value?.status != OrderStatus.started) return;

    try {
      _isLoading.value = true;
      _currentOrder.value = _currentOrder.value!.copyWith(
        status: OrderStatus.arrivedAtRestaurant,
      );

      await Future.delayed(const Duration(seconds: 1));
      Get.snackbar('Success', 'Arrived at restaurant!');
    } catch (e) {
      _error.value = 'Failed to update status: ${e.toString()}';
      Get.snackbar('Error', _error.value);
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> pickUpOrder() async {
    if (_currentOrder.value == null || _currentOrder.value?.status != OrderStatus.arrivedAtRestaurant) return;

    try {
      _isLoading.value = true;
      _currentOrder.value = _currentOrder.value!.copyWith(
        status: OrderStatus.pickedUp,
      );

      await Future.delayed(const Duration(seconds: 1));
      Get.snackbar('Success', 'Order picked up!');
    } catch (e) {
      _error.value = 'Failed to update status: ${e.toString()}';
      Get.snackbar('Error', _error.value);
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> arriveAtCustomer() async {
    if (_currentOrder.value == null || _currentOrder.value?.status != OrderStatus.pickedUp) return;

    try {
      _isLoading.value = true;
      _currentOrder.value = _currentOrder.value!.copyWith(
        status: OrderStatus.arrivedAtCustomer,
      );

      await Future.delayed(const Duration(seconds: 1));
      Get.snackbar('Success', 'Arrived at customer location!');
    } catch (e) {
      _error.value = 'Failed to update status: ${e.toString()}';
      Get.snackbar('Error', _error.value);
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> deliverOrder() async {
    if (_currentOrder.value == null || _currentOrder.value?.status != OrderStatus.arrivedAtCustomer) return;

    try {
      _isLoading.value = true;
      _currentOrder.value = _currentOrder.value!.copyWith(
        status: OrderStatus.delivered,
      );

      await Future.delayed(const Duration(seconds: 1));
      Get.snackbar('Success', 'Order delivered successfully!');
    } catch (e) {
      _error.value = 'Failed to update status: ${e.toString()}';
      Get.snackbar('Error', _error.value);
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> navigateToRestaurant() async {
    if (_currentOrder.value == null) return;

    final lat = _currentOrder.value!.restaurantLat;
    final lng = _currentOrder.value!.restaurantLng;
    await _navigateToLocation(lat, lng);
  }

  Future<void> navigateToCustomer() async {
    if (_currentOrder.value == null) return;

    final lat = _currentOrder.value!.customerLat;
    final lng = _currentOrder.value!.customerLng;
    await _navigateToLocation(lat, lng);
  }

  Future<void> _navigateToLocation(double lat, double lng) async {
    final googleMapsUrl = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving';

    if (await canLaunchUrlString(googleMapsUrl)) {
      await launchUrlString(googleMapsUrl);
    } else {
      _error.value = 'Could not launch navigation';
      Get.snackbar('Error', _error.value);
    }
  }

  Widget? getNavigationButton() {
    if (_currentOrder.value == null) return null;

    if (canStartTrip) {
      return ElevatedButton(
        onPressed: startTrip,
        child: const Text('Start Trip'),
      );
    } else if (canArriveAtRestaurant) {
      return ElevatedButton(
        onPressed: arriveAtRestaurant,
        child: const Text('Arrived at Restaurant'),
      );
    } else if (canPickUp) {
      return ElevatedButton(
        onPressed: pickUpOrder,
        child: const Text('Pick Up Order'),
      );
    } else if (canArriveAtCustomer) {
      return ElevatedButton(
        onPressed: arriveAtCustomer,
        child: const Text('Arrived at Customer'),
      );
    } else if (_currentOrder.value?.status == OrderStatus.arrivedAtCustomer) {
      return ElevatedButton(
        onPressed: deliverOrder,
        child: const Text('Deliver Order'),
      );
    } else if (_currentOrder.value?.status == OrderStatus.delivered) {
      return const Text('Order Delivered!');
    }
    
    return null;
  }
}
