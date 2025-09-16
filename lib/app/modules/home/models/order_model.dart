import 'dart:math' as math;

enum OrderStatus {
  assigned,
  started,
  arrivedAtRestaurant,
  pickedUp,
  arrivedAtCustomer,
  delivered,
  cancelled,
}

// Extension to get display text for OrderStatus
extension OrderStatusExtension on OrderStatus {
  String get displayText {
    switch (this) {
      case OrderStatus.assigned:
        return 'Assigned';
      case OrderStatus.started:
        return 'Started';
      case OrderStatus.arrivedAtRestaurant:
        return 'At Restaurant';
      case OrderStatus.pickedUp:
        return 'Picked Up';
      case OrderStatus.arrivedAtCustomer:
        return 'At Customer';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
  
  // Get the next status in the order flow
  OrderStatus? get nextStatus {
    switch (this) {
      case OrderStatus.assigned:
        return OrderStatus.started;
      case OrderStatus.started:
        return OrderStatus.arrivedAtRestaurant;
      case OrderStatus.arrivedAtRestaurant:
        return OrderStatus.pickedUp;
      case OrderStatus.pickedUp:
        return OrderStatus.arrivedAtCustomer;
      case OrderStatus.arrivedAtCustomer:
        return OrderStatus.delivered;
      case OrderStatus.delivered:
      case OrderStatus.cancelled:
        return null;
    }
  }
}

class Order {
  final String id;
  final String restaurantName;
  final String restaurantAddress;
  final String? restaurantPhone;
  final String customerName;
  final String customerAddress;
  final String? customerPhone;
  final double restaurantLat;
  final double restaurantLng;
  final double customerLat;
  final double customerLng;
  OrderStatus status;
  final DateTime orderTime;
  DateTime? deliveredTime;
  final List<OrderItem> items;
  final double totalAmount;
  double? distanceToRestaurant;
  double? distanceToCustomer;
  
  // Current location coordinates
  double? currentLat;
  double? currentLng;
  
  // Delivery instructions or notes
  final String? deliveryInstructions;

  // Create a mock order for testing
  factory Order.mock() {
    return Order(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      restaurantName: 'Burger Palace',
      restaurantAddress: '456 Food Street, Cupertino, CA 95014',
      restaurantPhone: '+14155552671',
      customerName: 'John Doe',
      customerAddress: '123 Main St, Sunnyvale, CA 94087',
      customerPhone: '+14155551234',
      restaurantLat: 31.6846,
      restaurantLng: 75.6392,
      customerLat: 31.6928,
      customerLng: 75.6415,
      orderTime: DateTime.now().subtract(const Duration(minutes: 30)),
      status: OrderStatus.started,
      items: [
        OrderItem(
          name: 'Classic Cheeseburger', 
          quantity: 2, 
          price: 12.99,
          notes: 'No onions, extra pickles'
        ),
        OrderItem(
          name: 'French Fries (Large)', 
          quantity: 1, 
          price: 4.99,
          notes: 'Add cheddar cheese and bacon'
        ),
        OrderItem(
          name: 'Chocolate Milkshake', 
          quantity: 1, 
          price: 5.99,
          notes: 'Extra thick'
        ),
      ],
      totalAmount: 36.96,
      deliveryInstructions: 'Please ring the doorbell twice',
    );
  }
  
  Order copyWith({
    String? id,
    String? restaurantName,
    String? restaurantAddress,
    String? customerName,
    String? customerAddress,
    double? restaurantLat,
    double? restaurantLng,
    double? customerLat,
    double? customerLng,
    OrderStatus? status,
    DateTime? orderTime,
    List<OrderItem>? items,
    double? totalAmount,
  }) {
    return Order(
      id: id ?? this.id,
      restaurantName: restaurantName ?? this.restaurantName,
      restaurantAddress: restaurantAddress ?? this.restaurantAddress,
      customerName: customerName ?? this.customerName,
      customerAddress: customerAddress ?? this.customerAddress,
      restaurantLat: restaurantLat ?? this.restaurantLat,
      restaurantLng: restaurantLng ?? this.restaurantLng,
      customerLat: customerLat ?? this.customerLat,
      customerLng: customerLng ?? this.customerLng,
      status: status ?? this.status,
      orderTime: orderTime ?? this.orderTime,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      distanceToRestaurant: distanceToRestaurant ?? this.distanceToRestaurant,
      distanceToCustomer: distanceToCustomer ?? this.distanceToCustomer,
      currentLat: currentLat ?? this.currentLat,
      currentLng: currentLng ?? this.currentLng,
    );
  }

  Order({
    required this.id,
    required this.restaurantName,
    required this.restaurantAddress,
    this.restaurantPhone,
    required this.customerName,
    required this.customerAddress,
    this.customerPhone,
    required this.restaurantLat,
    required this.restaurantLng,
    required this.customerLat,
    required this.customerLng,
    required this.orderTime,
    required this.items,
    required this.totalAmount,
    this.status = OrderStatus.assigned,
    this.deliveredTime,
    this.distanceToRestaurant,
    this.distanceToCustomer,
    this.currentLat,
    this.currentLng,
    this.deliveryInstructions,
  });
  
  // Method to update current location and calculate distances
  void updateLocation(double lat, double lng) {
    currentLat = lat;
    currentLng = lng;
    
    // Calculate distance to restaurant
    if (currentLat != null && currentLng != null) {
      distanceToRestaurant = _calculateDistance(
        currentLat!, 
        currentLng!, 
        restaurantLat, 
        restaurantLng
      );
      
      // Calculate distance to customer
      distanceToCustomer = _calculateDistance(
        currentLat!, 
        currentLng!, 
        customerLat, 
        customerLng
      );
    }
  }
  
  // Helper method to calculate distance between two coordinates in meters
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const int r = 6371000; // Earth's radius in meters
    final double dLat = (lat2 - lat1) * (3.141592653589793 / 180);
    final double dLon = (lon2 - lon1) * (3.141592653589793 / 180);
    final double a = 
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * (3.141592653589793 / 180)) * 
        math.cos(lat2 * (3.141592653589793 / 180)) * 
        math.sin(dLon / 2) * 
        math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }
  
  // Check if driver is within 50m of a location
  bool isNearLocation(double targetLat, double targetLng) {

    print("targetLat $targetLat");
    print("targetLng $targetLng");
    print("currentLat $currentLat");
    print("currentLng $currentLng");

    if (currentLat == null || currentLng == null) return false;
    final distance = _calculateDistance(
      currentLat!, 
      currentLng!, 
      targetLat, 
      targetLng
    );
    print("Distance: $distance");
    return distance <= 50; // 50 meters
  }
  
  // Check if next status is allowed
  bool canChangeToStatus(OrderStatus newStatus) {
    switch (status) {
      case OrderStatus.assigned:
        return newStatus == OrderStatus.started || newStatus == OrderStatus.cancelled;
      case OrderStatus.started:
        return newStatus == OrderStatus.arrivedAtRestaurant || newStatus == OrderStatus.cancelled;
      case OrderStatus.arrivedAtRestaurant:
        return newStatus == OrderStatus.pickedUp || newStatus == OrderStatus.cancelled;
      case OrderStatus.pickedUp:
        return newStatus == OrderStatus.arrivedAtCustomer || newStatus == OrderStatus.cancelled;
      case OrderStatus.arrivedAtCustomer:
        return newStatus == OrderStatus.delivered || newStatus == OrderStatus.cancelled;
      case OrderStatus.delivered:
      case OrderStatus.cancelled:
        return false;
    }
  }

  // Sample order for testing
  factory Order.sample() {
    return Order(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      restaurantName: 'Burger King',
      restaurantAddress: '456 Food Street, New York, NY',
      customerName: 'John Doe',
      customerAddress: '123 Main St, New York, NY',
      restaurantLat: 31.6846,
      restaurantLng: 75.6392,
      customerLat: 31.6928,
      customerLng: 75.6415,
      status: OrderStatus.assigned,
      orderTime: DateTime.now(),
      items: [
        OrderItem(name: 'Whopper', quantity: 1, price: 5.99),
        OrderItem(name: 'Fries', quantity: 1, price: 2.99),
        OrderItem(name: 'Coke', quantity: 1, price: 1.99),
      ],
      totalAmount: 10.97,
    );
  }
}

class OrderItem {
  final String name;
  final int quantity;
  final double price;
  final String? notes;
  
  const OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
    this.notes,
  });
  
  // Calculate total price for this item (price * quantity)
  double get totalPrice => price * quantity;
  
  // Create a copy with updated values
  OrderItem copyWith({
    String? name,
    int? quantity,
    double? price,
    String? notes,
  }) {
    return OrderItem(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      notes: notes ?? this.notes,
    );
  }
  
  // Convert to map for serialization
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'price': price,
      if (notes != null) 'notes': notes,
    };
  }
  
  // Create from map for deserialization
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      name: map['name'] as String,
      quantity: map['quantity'] as int,
      price: (map['price'] as num).toDouble(),
      notes: map['notes'] as String?,
    );
  }
  
  @override
  String toString() {
    return 'OrderItem(name: $name, quantity: $quantity, price: $price, notes: $notes)';
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is OrderItem &&
      other.name == name &&
      other.quantity == quantity &&
      other.price == price &&
      other.notes == notes;
  }
  
  @override
  int get hashCode {
    return name.hashCode ^
      quantity.hashCode ^
      price.hashCode ^
      (notes?.hashCode ?? 0);
  }
}
