import 'package:ecommerceapp/ui_helper/responsive_extension.dart';
import 'package:flutter/material.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'My Orders',
          style: context.headlineSmall,
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: context.responsiveIconSize(),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        padding: context.responsivePadding,
        physics: context.scrollPhysics,
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            margin: EdgeInsets.only(bottom: context.rh(2)),
            padding: context.cardPadding,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(context.borderRadius),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: context.rw(15),
                      height: context.rw(15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(context.borderRadius),
                        image: const DecorationImage(
                          image: NetworkImage(
                            'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=500',
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: context.rw(3)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order #${1000 + index}',
                            style: context.titleSmall,
                          ),
                          SizedBox(height: context.rh(0.5)),
                          Text(
                            'Margherita Pizza, Chicken Burger...',
                            style: context.bodySmall.copyWith(
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: context.rh(0.5)),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: context.responsiveIconSize(baseSize: 12),
                                color: Colors.grey.shade500,
                              ),
                              SizedBox(width: context.rw(1)),
                              Text(
                                '24 Feb 2026',
                                style: context.bodySmall.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              SizedBox(width: context.rw(3)),
                              Icon(
                                Icons.access_time,
                                size: context.responsiveIconSize(baseSize: 12),
                                color: Colors.grey.shade500,
                              ),
                              SizedBox(width: context.rw(1)),
                              Text(
                                '07:30 PM',
                                style: context.bodySmall.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: context.rh(1.5)),
                Divider(color: Colors.grey.shade200),
                SizedBox(height: context.rh(1)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Amount',
                          style: context.bodySmall.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          '\$24.97',
                          style: context.titleSmall.copyWith(
                            color: Colors.orange.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.rw(3),
                        vertical: context.rh(0.5),
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor('Delivered').withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Delivered',
                        style: context.bodySmall.copyWith(
                          color: _getStatusColor('Delivered'),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        // View order details
                      },
                      child: Text(
                        'View Details',
                        style: context.bodySmall.copyWith(
                          color: Colors.orange.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Delivered':
        return Colors.green;
      case 'Preparing':
        return Colors.orange;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}