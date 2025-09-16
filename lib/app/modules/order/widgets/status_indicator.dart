import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:driver_app/app/modules/home/models/order_model.dart' show OrderStatus;

class StatusIndicator extends StatelessWidget {
  final OrderStatus status;
  final bool isActive;
  final bool isCompleted;
  final String? label;
  final String? time;

  const StatusIndicator({
    Key? key,
    required this.status,
    this.isActive = false,
    this.isCompleted = false,
    this.label,
    this.time,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status dot
            Container(
              width: 24.r,
              height: 24.r,
              decoration: BoxDecoration(
                color: isCompleted || isActive 
                    ? _getStatusColor(status, theme) 
                    : Colors.grey[300],
                shape: BoxShape.circle,
                border: isActive 
                    ? Border.all(
                        color: theme.primaryColor,
                        width: 2,
                      ) 
                    : null,
              ),
              child: isCompleted
                  ? Icon(
                      Icons.check,
                      size: 16.r,
                      color: Colors.white,
                    )
                  : null,
            ),
            
            // Line between dots
            if (status != OrderStatus.cancelled && status != OrderStatus.delivered)
              Container(
                width: 40.w,
                height: 2,
                color: isCompleted 
                    ? _getStatusColor(status, theme)
                    : Colors.grey[300],
                margin: EdgeInsets.symmetric(horizontal: 8.w),
              ),
          ],
        ),
        
        // Status label and time
        if (label != null || time != null) ...[
          SizedBox(height: 8.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (label != null)
                Text(
                  label!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    color: isActive ? _getStatusColor(status, theme) : theme.textTheme.bodySmall?.color,
                  ),
                ),
              if (time != null)
                Text(
                  time!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
  
  // Helper method to get status color
  Color _getStatusColor(OrderStatus status, ThemeData theme) {
    switch (status) {
      case OrderStatus.assigned:
        return Colors.green;
      case OrderStatus.started:
        return Colors.green;
      case OrderStatus.arrivedAtRestaurant:
        return Colors.green;
      case OrderStatus.pickedUp:
        return Colors.green;
      case OrderStatus.arrivedAtCustomer:
        return Colors.green;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }
}
