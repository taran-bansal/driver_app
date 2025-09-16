import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../home/models/order_model.dart';
import 'order_controller.dart';
import 'package:driver_app/app/modules/order/widgets/order_timeline.dart';
import 'package:driver_app/app/modules/order/widgets/location_card.dart';
import 'package:driver_app/app/modules/order/widgets/order_summary_card.dart';

class OrderScreen extends GetView<OrderController> {
  const OrderScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Order Details'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading && controller.currentOrder == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final order = controller.currentOrder;
        if (order == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('No active order assigned'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.loadOrder(),
                  child: const Text('Check for New Orders'),
                ),
              ],
            ),
          );
        }

        // Check if driver is at restaurant or customer location
        final isAtRestaurant = order.distanceToRestaurant != null && 
            order.distanceToRestaurant! <= 50; // 50 meters
        final isAtCustomer = order.distanceToCustomer != null && 
            order.distanceToCustomer! <= 50; // 50 meters
            
        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Status Header
              Container(
                padding: EdgeInsets.all(16.r),
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.id.substring(0, 8).toUpperCase()}',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    OrderTimeline(
                      currentStatus: order.status,
                      orderTime: order.orderTime,
                    ),

                    // Action Buttons
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16
                      ),
                      child: _buildActionButtons(
                        order,
                        isAtRestaurant,
                        isAtCustomer,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Location Cards
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.r,
                ),
                child: Column(
                  children: [
                    LocationCard(
                      title: 'Pickup from',
                      name: order.restaurantName,
                      address: order.restaurantAddress,
                      phoneNumber: order.restaurantPhone,
                      onCallPressed: order.restaurantPhone != null ? () => _makePhoneCall(order.restaurantPhone!) : null,
                      onNavigatePressed: () => _launchMaps(
                        order.restaurantLat,
                        order.restaurantLng,
                      ),
                      isActive: order.status == OrderStatus.assigned || 
                              order.status == OrderStatus.started ||
                              order.status == OrderStatus.arrivedAtRestaurant,
                    ),
                    SizedBox(height: 12.h),
                    LocationCard(
                      title: 'Deliver to',
                      name: order.customerName,
                      address: order.customerAddress,
                      phoneNumber: order.customerPhone,
                      onCallPressed: order.customerPhone != null ? () => _makePhoneCall(order.customerPhone!) : null,
                      onNavigatePressed: () => _launchMaps(
                        order.customerLat,
                        order.customerLng,
                      ),
                      isActive: order.status == OrderStatus.pickedUp || 
                              order.status == OrderStatus.arrivedAtCustomer,
                    ),
                  ],
                ),
              ),
              
              // Order Summary
              OrderSummaryCard(
                items: order.items,
                totalAmount: order.totalAmount,
                currency: '₹',
              ),
              
            ],
          ),
        );
      }),
    );
  }

  // Build action buttons based on order status
  Widget _buildActionButtons(Order order, bool isAtRestaurant, bool isAtCustomer) {
    // If order is already delivered or cancelled, show status message
    if (order.status == OrderStatus.delivered || order.status == OrderStatus.cancelled) {
      return _buildStatusMessage(
        order.status == OrderStatus.delivered 
            ? 'Order Delivered Successfully!' 
            : 'Order Cancelled',
        order.status == OrderStatus.delivered ? Colors.green : Colors.red,
      );
    }
    
    final OrderController controller = Get.find();
    
    return Obx(() {
      final isLoading = controller.isLoading;
      
      // Get the next status in the flow
      final nextStatus = order.status.nextStatus;
      
      // If no next status (shouldn't happen as we check for delivered/cancelled above)
      if (nextStatus == null) {
        return const SizedBox.shrink();
      }
      
      // Determine button text based on next status
      String buttonText;
      switch (nextStatus) {
        case OrderStatus.started:
          buttonText = 'Start Delivery';
          break;
        case OrderStatus.arrivedAtRestaurant:
          buttonText = 'Arrived at Restaurant';
          break;
        case OrderStatus.pickedUp:
          buttonText = 'Picked Up Order';
          break;
        case OrderStatus.arrivedAtCustomer:
          buttonText = 'Arrived at Customer';
          break;
        case OrderStatus.delivered:
          buttonText = 'Complete Delivery';
          break;
        case OrderStatus.assigned:
        case OrderStatus.cancelled:
          return const SizedBox.shrink();
      }
      
      // Show the button to move to next status
      return _buildButton(
        buttonText,
        isLoading,
        () => controller.updateOrderStatus(nextStatus),
      );
    });
  }
  
  Widget _buildButton(String text, bool isLoading, VoidCallback onPressed, {bool enabled = true}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: enabled && !isLoading ? onPressed : null,
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(Get.context!).colorScheme.onPrimary,
                  ),
                ),
              )
            : Text(text),
      ),
    );
  }
  
  Widget _buildStatusMessage(String message, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          color: color,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
  
  // Launch phone call
  Future<void> _makePhoneCall(String phoneNumber) async {
    if (phoneNumber.isEmpty) {
      Get.snackbar('Error', 'Phone number not available');
      return;
    }
    
    final url = 'tel:$phoneNumber';
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    } else {
      Get.snackbar('Error', 'Could not launch phone call');
    }
  }

  // Launch Google Maps for navigation
  Future<void> _launchMaps(double? lat, double? lng) async {
    if (lat == null || lng == null) {
      Get.snackbar('Error', 'Location coordinates not available');
      return;
    }
    
    final url = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving&dir_action=navigate';
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    } else {
      Get.snackbar('Error', 'Could not launch maps');
    }
  }
}