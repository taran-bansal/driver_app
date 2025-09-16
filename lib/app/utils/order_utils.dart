import 'package:flutter/material.dart';

import '../modules/home/models/order_model.dart';

Color getStatusColor(OrderStatus status, BuildContext context) {
  switch (status) {
    case OrderStatus.assigned:
      return Colors.blue;
    case OrderStatus.started:
      return Colors.lightBlue;
    case OrderStatus.arrivedAtRestaurant:
      return Colors.orange;
    case OrderStatus.pickedUp:
      return Colors.deepOrange;
    case OrderStatus.arrivedAtCustomer:
      return Colors.purple;
    case OrderStatus.delivered:
      return Colors.green;
    case OrderStatus.cancelled:
      return Colors.red;
  }
}
