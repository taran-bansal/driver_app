import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import 'package:driver_app/app/modules/home/models/order_model.dart';
import 'status_indicator.dart';

class OrderTimeline extends StatelessWidget {
  final OrderStatus currentStatus;
  final DateTime orderTime;
  final DateTime? deliveredTime;

  const OrderTimeline({
    Key? key,
    required this.currentStatus,
    required this.orderTime,
    this.deliveredTime,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final theme = Theme.of(context);
    
    // Calculate times in sequence
    final startTime = orderTime;
    final arrivedAtRestaurantTime = currentStatus.index >= OrderStatus.arrivedAtRestaurant.index
        ? startTime.add(const Duration(minutes: 5))
        : now;
    final pickedUpTime = currentStatus.index >= OrderStatus.pickedUp.index
        ? arrivedAtRestaurantTime.add(const Duration(minutes: 10))
        : now;
    final arrivedAtCustomerTime = currentStatus.index >= OrderStatus.arrivedAtCustomer.index
        ? pickedUpTime.add(const Duration(minutes: 15))
        : now;
    final deliveredTime = this.deliveredTime ?? 
        (currentStatus == OrderStatus.delivered 
            ? arrivedAtCustomerTime.add(const Duration(minutes: 5))
            : now);
    
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      margin: EdgeInsets.symmetric(vertical: 8.h),
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(12.r),
            child: Text(
              'Order Status',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.primaryColor,
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1),
          SizedBox(height: 8.h),
          _buildTimelineItem(
            context,
            status: OrderStatus.started,
            title: 'Order Confirmed',
            subtitle: 'Your order has been confirmed',
            time: startTime,
            isActive: currentStatus == OrderStatus.started,
            isCompleted: currentStatus.index > OrderStatus.started.index,
            isFirst: true,
          ),
          _buildTimelineItem(
            context,
            status: OrderStatus.arrivedAtRestaurant,
            title: 'Arrived at Restaurant',
            subtitle: 'Driver has arrived at the restaurant',
            time: arrivedAtRestaurantTime,
            isActive: currentStatus == OrderStatus.arrivedAtRestaurant,
            isCompleted: currentStatus.index > OrderStatus.arrivedAtRestaurant.index,
          ),
          _buildTimelineItem(
            context,
            status: OrderStatus.pickedUp,
            title: 'Order Picked Up',
            subtitle: 'Driver has picked up your order',
            time: pickedUpTime,
            isActive: currentStatus == OrderStatus.pickedUp,
            isCompleted: currentStatus.index > OrderStatus.pickedUp.index,
          ),
          _buildTimelineItem(
            context,
            status: OrderStatus.arrivedAtCustomer,
            title: 'Arrived at Your Location',
            subtitle: 'Driver has arrived with your order',
            time: arrivedAtCustomerTime,
            isActive: currentStatus == OrderStatus.arrivedAtCustomer,
            isCompleted: currentStatus.index > OrderStatus.arrivedAtCustomer.index,
          ),
          if (currentStatus == OrderStatus.delivered)
            _buildTimelineItem(
              context,
              status: OrderStatus.delivered,
              title: 'Order Delivered',
              subtitle: 'Enjoy your meal!',
              time: deliveredTime,
              isActive: true,
              isCompleted: true,
              isLast: true,
            ),
          SizedBox(height: 8.h),
        ],
      ),
    );
  }
  
  Widget _buildTimelineItem(
    BuildContext context, {
    required OrderStatus status,
    required String title,
    String? subtitle,
    required DateTime time,
    required bool isActive,
    required bool isCompleted,
    bool isFirst = false,
    bool isLast = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
      margin: EdgeInsets.only(
        left: 12.w,
        right: 12.w,
        top: isFirst ? 0 : 4.h,
        bottom: isLast ? 0 : 4.h,
      ),
      decoration: BoxDecoration(
        color: isActive ? colorScheme.primary.withOpacity(0.05) : Colors.transparent,
        borderRadius: BorderRadius.circular(12.r),
        border: isActive 
            ? Border.all(color: colorScheme.primary.withOpacity(0.2))
            : null,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timeline line and dot
            Container(
              width: 32.w,
              margin: EdgeInsets.only(right: 8.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Top connector line (hidden for first item)
                  if (!isFirst) ...[
                    Container(
                      width: 2,
                      height: 16.h,
                      color: isCompleted 
                          ? colorScheme.primary 
                          : Colors.grey[300],
                      margin: EdgeInsets.only(bottom: 4.h),
                    ),
                  ] else
                    SizedBox(height: 4.h),
                  
                  // Status dot
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 20.r,
                    height: 20.r,
                    decoration: BoxDecoration(
                      color: isCompleted 
                          ? colorScheme.primary 
                          : (isActive 
                              ? colorScheme.primary.withOpacity(0.1) 
                              : Colors.grey[300]),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isActive 
                            ? colorScheme.primary 
                            : (isCompleted 
                                ? colorScheme.primary 
                                : Colors.grey[400]!),
                        width: isActive ? 2.5 : 1.5,
                      ),
                      boxShadow: isActive || isCompleted
                          ? [
                              BoxShadow(
                                color: colorScheme.primary.withOpacity(0.3),
                                blurRadius: 8,
                                spreadRadius: 0,
                              )
                            ]
                          : null,
                    ),
                    child: isCompleted
                        ? Icon(
                            Icons.check,
                            size: 14.r,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  
                  // Bottom connector line (hidden for last item)
                  if (!isLast) ...[
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: EdgeInsets.only(top: 4.h),
                        decoration: BoxDecoration(
                          gradient: isCompleted
                              ? LinearGradient(
                                  colors: [
                                    colorScheme.primary,
                                    colorScheme.primary.withOpacity(0.3),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                )
                              : null,
                          color: isCompleted ? null : Colors.grey[300],
                        ),
                      ),
                    ),
                  ] else
                    SizedBox(height: 4.h),
                ],
              ),
            ),
            
            // Status details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: isActive || isCompleted 
                                ? FontWeight.w600 
                                : FontWeight.normal,
                            color: isActive 
                                ? colorScheme.primary
                                : (isCompleted 
                                    ? theme.textTheme.bodyLarge?.color
                                    : theme.textTheme.bodyLarge?.color?.withOpacity(0.7)),
                            fontSize: 15.sp,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        _formatTime(time),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isActive || isCompleted
                              ? colorScheme.primary.withOpacity(0.8)
                              : theme.hintColor,
                          fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isActive || isCompleted
                            ? colorScheme.primary.withOpacity(0.7)
                            : theme.hintColor,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    
    if (difference.inDays > 7) {
      // If more than a week ago, show the full date
      return DateFormat('MMM d, y • h:mm a').format(time);
    } else if (difference.inDays > 1) {
      // If more than 1 day ago, show the day of the week
      return '${_getWeekday(time.weekday)} • ${_format12Hour(time)}';
    } else if (difference.inDays == 1) {
      // If yesterday
      return 'Yesterday • ${_format12Hour(time)}';
    } else if (difference.inHours > 1) {
      // If more than 1 hour ago today
      return 'Today • ${_format12Hour(time)}';
    } else if (difference.inMinutes > 1) {
      // If more than 1 minute ago
      return '${difference.inMinutes}m ago';
    } else {
      // Just now
      return 'Just now';
    }
  }
  
  String _format12Hour(DateTime time) {
    return DateFormat('h:mm a').format(time);
  }
  
  String _getWeekday(int weekday) {
    return DateFormat('EEEE').format(DateTime(0, 1, weekday + 1));
  }
}
