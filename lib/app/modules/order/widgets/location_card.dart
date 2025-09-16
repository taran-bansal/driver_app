import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher_string.dart' show canLaunchUrlString, launchUrlString;

class LocationCard extends StatelessWidget {
  final String title;
  final String name;
  final String address;
  final String? phoneNumber;
  final VoidCallback? onCallPressed;
  final VoidCallback? onNavigatePressed;
  final bool isActive;
  final String? distance;
  final String? estimatedTime;

  const LocationCard({
    Key? key,
    required this.title,
    required this.name,
    required this.address,
    this.phoneNumber,
    this.onCallPressed,
    this.onNavigatePressed,
    this.isActive = false,
    this.distance,
    this.estimatedTime,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(
          color: isActive 
              ? theme.primaryColor.withOpacity(0.5)
              : theme.dividerColor.withOpacity(0.5),
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with title and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.hintColor,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                if (isActive)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      'CURRENT STOP',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 10.sp,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 8.h),
            
            // Location name and address
            Text(
              name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              address,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.hintColor,
              ),
            ),
            
            // Distance and ETA
            if (distance != null || estimatedTime != null) ...[
              SizedBox(height: 8.h),
              Row(
                children: [
                  if (distance != null) ...[
                    _buildInfoChip(
                      context,
                      icon: Icons.place,
                      text: distance!,
                    ),
                    SizedBox(width: 8.w),
                  ],
                  if (estimatedTime != null)
                    _buildInfoChip(
                      context,
                      icon: Icons.access_time,
                      text: estimatedTime!,
                    ),
                ],
              ),
            ],
            
            // Action buttons
            SizedBox(height: 12.h),
            Row(
              children: [
                if (phoneNumber != null)
                  _buildActionButton(
                    context,
                    icon: Icons.phone,
                    label: 'Call',
                    onPressed: onCallPressed ?? () => _makePhoneCall(phoneNumber!),
                  ),
                SizedBox(width: 8.w),
                _buildActionButton(
                  context,
                  icon: Icons.directions,
                  label: 'Navigate',
                  onPressed: onNavigatePressed,
                  isPrimary: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoChip(
    BuildContext context, {
    required IconData icon,
    required String text,
  }) {
    final theme = Theme.of(context);
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: theme.dividerColor.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14.r,
            color: theme.hintColor,
          ),
          SizedBox(width: 4.w),
          Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.hintColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    bool isPrimary = false,
  }) {
    final theme = Theme.of(context);
    final isNavigateButton = label.toLowerCase().contains('navigate');
    final buttonColor = isNavigateButton ? Colors.green : theme.primaryColor;
    
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: 16.r,
          color: isPrimary ? Colors.white : buttonColor,
        ),
        label: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: isPrimary ? Colors.white : buttonColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? buttonColor : theme.cardColor,
          foregroundColor: isPrimary ? Colors.white : buttonColor,
          elevation: 0,
          padding: EdgeInsets.symmetric(vertical: 10.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
            side: isPrimary
                ? BorderSide.none
                : BorderSide(color: theme.dividerColor.withOpacity(0.5)),
          ),
        ),
      ),
    );
  }
  
  void _makePhoneCall(String phoneNumber) async {
    final url = 'tel:$phoneNumber';
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    }
  }
}
