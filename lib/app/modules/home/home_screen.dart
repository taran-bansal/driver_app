import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'home_controller.dart';
import 'package:driver_app/app/routes/app_routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeController controller = Get.find<HomeController>();
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: controller.logout,
          ),
        ],
      ),
      body: _buildDashboardTab(context),
    );
  }

  Widget _buildDashboardTab(BuildContext context) {
    return Column(
      children: [
        // Header with Status
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good ${_getGreeting()}',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        'John D.',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10.w,
                          height: 10.w,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'Online',
                          style: TextStyle(
                            color: Colors.green[800],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Add stats row
              SizedBox(height: 16.h),
              _buildStatsRow(context),
            ],
          ),
        ),

        // Main Content
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              // Handle refresh
              await Future.delayed(Duration(seconds: 1));
            },
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(16.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Current Delivery Card
                  _buildDeliveryCard(context),
                  
                  // Quick Actions
                  SizedBox(height: 24.h),
                  Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  _buildQuickActions(context),
                  
                  // Recent Deliveries
                  SizedBox(height: 24.h),
                  _buildRecentDeliveries(context),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatItem(
          icon: Icons.local_shipping_rounded,
          value: '12',
          label: 'Today',
          color: Colors.blue,
        ),
        _buildStatItem(
          icon: Icons.attach_money_rounded,
          value: '\$245',
          label: 'Earnings',
          color: Colors.green,
        ),
        _buildStatItem(
          icon: Icons.star_rounded,
          value: '4.9',
          label: 'Rating',
          color: Colors.amber,
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20.r),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Current Delivery',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    'In Progress',
                    style: TextStyle(
                      color: Colors.orange[800],
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            _buildDeliveryStep(
              icon: Icons.restaurant,
              title: 'Pickup from',
              address: 'Burger King, 123 Main St',
              time: '10:00 AM - 10:15 AM',
              isCompleted: true,
            ),
            _buildDeliveryStep(
              icon: Icons.location_on,
              title: 'Deliver to',
              address: 'John Smith, 456 Oak Ave',
              time: '10:20 AM - 10:35 AM',
              isCompleted: false,
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Order rejected'),
                          backgroundColor: Colors.red,
                          behavior: SnackBarBehavior.floating,
                          margin: EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      side: BorderSide(color: Colors.red),
                    ),
                    child: Text(
                      'Reject',
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.toNamed(AppRoutes.orderDetails);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                    ),
                    child: Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      {'icon': Icons.history, 'label': 'History', 'onTap': () {}},
      {'icon': Icons.help_outline, 'label': 'Help', 'onTap': () {}},
      {'icon': Icons.settings, 'label': 'Settings', 'onTap': () {}},
      {'icon': Icons.support_agent, 'label': 'Support', 'onTap': () {}},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.8,
        crossAxisSpacing: 8.w,
        mainAxisSpacing: 8.h,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: actions[index]['onTap'] as void Function()?,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  actions[index]['icon'] as IconData?,
                  color: Colors.blue,
                  size: 24.r,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                actions[index]['label'] as String,
                style: TextStyle(fontSize: 12.sp),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecentDeliveries(BuildContext context) {
    final deliveries = [
      {'id': '#12345', 'status': 'Delivered', 'time': '2:30 PM', 'amount': '\$12.50'},
      {'id': '#12344', 'status': 'Delivered', 'time': '1:15 PM', 'amount': '\$18.75'},
      {'id': '#12343', 'status': 'Delivered', 'time': '11:45 AM', 'amount': '\$9.99'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Deliveries',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12.h),
        ...deliveries.map((delivery) => _buildDeliveryItem(context, delivery)).toList(),
        TextButton(
          onPressed: () {},
          child: Text('View All', style: TextStyle(color: Colors.blue)),
        ),
      ],
    );
  }

  Widget _buildDeliveryItem(BuildContext context, Map<String, String> delivery) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      child: ListTile(
        leading: Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: Colors.green[50],
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.delivery_dining, color: Colors.green),
        ),
        title: Text('Order ${delivery['id']}'),
        subtitle: Text(delivery['time']!),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              delivery['amount']!,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
              ),
            ),
            Text(
              delivery['status']!,
              style: TextStyle(
                color: Colors.green,
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
        onTap: () {
          // Handle delivery item tap
        },
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  Widget _buildStatusStep(int step, String label, bool isCompleted) {
    return Column(
      children: [
        Container(
          width: 32.r,
          height: 32.r,
          decoration: BoxDecoration(
            color: isCompleted ? const Color(0xFF4CAF50) : Colors.grey[300],
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isCompleted
                ? Icon(Icons.check, color: Colors.white, size: 16.r)
                : Text(
                    '$step',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.bold,
                      fontSize: 12.sp,
                    ),
                  ),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            color: isCompleted ? const Color(0xFF2E7D32) : Colors.grey[600],
            fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusLine(bool isCompleted) {
    return Container(
      width: 24.w,
      height: 2.h,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      color: isCompleted ? Colors.blue[700] : Colors.grey[300],
    );
  }

  Widget _buildDeliveryStep({
    required IconData icon,
    required String title,
    required String address,
    required String time,
    required bool isCompleted,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: isCompleted ? Colors.green[50] : Colors.grey[100],
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Icon(
              icon,
              color: isCompleted ? Colors.green : Colors.grey[600],
              size: 20.r,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  address,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  time,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          if (isCompleted)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 14.r),
                  SizedBox(width: 4.w),
                  Text(
                    'Completed',
                    style: TextStyle(
                      color: Colors.green[800],
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            'No delivery history yet',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          SizedBox(height: 8),
          Text(
            'Your completed deliveries will appear here',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    return ListView(
      padding: EdgeInsets.all(16.r),
      children: [
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.account_circle),
                title: Text('Profile'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  Get.snackbar('Coming Soon', 'Profile settings will be available soon');
                },
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.notifications),
                title: Text('Notifications'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  Get.snackbar('Coming Soon', 'Notification settings will be available soon');
                },
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.help_outline),
                title: Text('Help & Support'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  Get.snackbar('Coming Soon', 'Help & support will be available soon');
                },
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        Card(
          child: ListTile(
            leading: Icon(Icons.info_outline, color: Colors.blue),
            title: Text('About'),
            subtitle: Text('Driver App v1.0.0'),
            onTap: () {
              Get.snackbar('About', 'Driver App v1.0.0');
            },
          ),
        ),
      ],
    );
  }
}
