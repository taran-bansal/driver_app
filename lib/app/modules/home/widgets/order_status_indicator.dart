import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/order_model.dart';

class OrderStatusIndicator extends StatelessWidget {
  final OrderStatus status;
  final bool isAtRestaurant;
  final bool isAtCustomer;

  const OrderStatusIndicator({
    Key? key,
    required this.status,
    this.isAtRestaurant = false,
    this.isAtCustomer = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Status',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: 16.h),
            _buildStatusRow(
              context,
              'Assigned',
              status.index >= OrderStatus.assigned.index,
              isActive: status == OrderStatus.assigned,
            ),
            _buildDivider(
                context, status.index > OrderStatus.assigned.index),
            _buildStatusRow(
              context,
              'Picked Up',
              status.index >= OrderStatus.pickedUp.index,
              isActive: status == OrderStatus.pickedUp,
              isNextAction: status == OrderStatus.assigned && isAtRestaurant,
            ),
            _buildDivider(
                context, status.index > OrderStatus.pickedUp.index),
            _buildStatusRow(
              context,
              'Delivered',
              status.index >= OrderStatus.delivered.index,
              isActive: status == OrderStatus.delivered,
              isNextAction: status == OrderStatus.pickedUp && isAtCustomer,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(
    BuildContext context,
    String label,
    bool isCompleted, {
    bool isActive = false,
    bool isNextAction = false,
  }) {
    return Row(
      children: [
        Container(
          width: 24.r,
          height: 24.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive || isNextAction
                ? Theme.of(context).colorScheme.primary
                : isCompleted
                    ? Colors.green
                    : Colors.grey[300],
          ),
          child: isCompleted
              ? Icon(
                  Icons.check,
                  size: 16.r,
                  color: Colors.white,
                )
              : null,
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: isActive || isNextAction
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: isActive || isNextAction
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
          ),
        ),
        if (isNextAction)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              'Next Step',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
      ],
    );
  }

  Widget _buildDivider(BuildContext context, bool isActive) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Container(
        height: 20.h,
        width: 2.w,
        margin: EdgeInsets.only(left: 11.r, right: 11.r),
        color: isActive
            ? Theme.of(context).colorScheme.primary
            : Colors.grey[300],
      ),
    );
  }
}
