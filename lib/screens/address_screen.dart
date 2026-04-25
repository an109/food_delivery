import 'package:ecommerceapp/ui_helper/responsive_extension.dart';
import 'package:flutter/material.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  List<Map<String, dynamic>> addresses = [
    {
      'type': 'Home',
      'address': '123 Main Street, Apt 4B',
      'area': 'Downtown',
      'city': 'New York, NY 10001',
      'isDefault': true,
    },
    {
      'type': 'Work',
      'address': '456 Business Ave, Suite 200',
      'area': 'Financial District',
      'city': 'New York, NY 10005',
      'isDefault': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Saved Addresses',
          style: context.headlineSmall,
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: context.responsiveIconSize(),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.add,
              size: context.responsiveIconSize(),
            ),
            onPressed: () {
              // Add new address
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: context.responsivePadding,
        physics: context.scrollPhysics,
        itemCount: addresses.length,
        itemBuilder: (context, index) {
          final address = addresses[index];
          return Container(
            margin: EdgeInsets.only(bottom: context.rh(2)),
            padding: context.cardPadding,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(context.borderRadius),
              border: address['isDefault']
                  ? Border.all(color: Colors.orange.shade700, width: 2)
                  : null,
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
                      padding: EdgeInsets.all(context.rw(2)),
                      decoration: BoxDecoration(
                        color: address['type'] == 'Home'
                            ? Colors.blue.shade50
                            : Colors.purple.shade50,
                        borderRadius: BorderRadius.circular(context.borderRadius),
                      ),
                      child: Icon(
                        address['type'] == 'Home'
                            ? Icons.home
                            : Icons.work,
                        color: address['type'] == 'Home'
                            ? Colors.blue
                            : Colors.purple,
                        size: context.responsiveIconSize(baseSize: 24),
                      ),
                    ),
                    SizedBox(width: context.rw(3)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                address['type'],
                                style: context.titleSmall,
                              ),
                              if (address['isDefault']) ...[
                                SizedBox(width: context.rw(2)),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: context.rw(2),
                                    vertical: context.rh(0.3),
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Default',
                                    style: context.bodySmall.copyWith(
                                      color: Colors.orange.shade700,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          SizedBox(height: context.rh(0.5)),
                          Text(
                            address['address'],
                            style: context.bodyMedium,
                          ),
                          Text(
                            '${address['area']}, ${address['city']}',
                            style: context.bodySmall.copyWith(
                              color: Colors.grey.shade600,
                            ),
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
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (!address['isDefault'])
                      TextButton(
                        onPressed: () {
                          setState(() {
                            for (var addr in addresses) {
                              addr['isDefault'] = false;
                            }
                            addresses[index]['isDefault'] = true;
                          });
                        },
                        child: Text(
                          'Set as Default',
                          style: context.bodySmall.copyWith(
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ),
                    SizedBox(width: context.rw(2)),
                    IconButton(
                      icon: Icon(
                        Icons.edit_outlined,
                        size: context.responsiveIconSize(baseSize: 20),
                        color: Colors.grey.shade600,
                      ),
                      onPressed: () {
                        // Edit address
                      },
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        size: context.responsiveIconSize(baseSize: 20),
                        color: Colors.red,
                      ),
                      onPressed: () {
                        setState(() {
                          addresses.removeAt(index);
                        });
                      },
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
}