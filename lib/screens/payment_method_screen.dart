import 'package:ecommerceapp/ui_helper/responsive_extension.dart';
import 'package:flutter/material.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  List<Map<String, dynamic>> paymentMethods = [
    {
      'type': 'Visa',
      'last4': '4242',
      'expiry': '12/25',
      'isDefault': true,
      'icon': Icons.credit_card,
    },
    {
      'type': 'Mastercard',
      'last4': '8888',
      'expiry': '08/24',
      'isDefault': false,
      'icon': Icons.credit_card,
    },
    {
      'type': 'PayPal',
      'email': 'john.doe@example.com',
      'isDefault': false,
      'icon': Icons.paypal,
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
          'Payment Methods',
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
              // Add new payment method
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Payment Methods List
          Expanded(
            child: ListView.builder(
              padding: context.responsivePadding,
              physics: context.scrollPhysics,
              itemCount: paymentMethods.length,
              itemBuilder: (context, index) {
                final method = paymentMethods[index];
                return Container(
                  margin: EdgeInsets.only(bottom: context.rh(2)),
                  padding: context.cardPadding,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(context.borderRadius),
                    border: method['isDefault']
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
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(context.borderRadius),
                            ),
                            child: Icon(
                              method['icon'],
                              color: Colors.blue,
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
                                      method['type'],
                                      style: context.titleSmall,
                                    ),
                                    if (method['isDefault']) ...[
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
                                if (method.containsKey('last4'))
                                  Text(
                                    '**** **** **** ${method['last4']}',
                                    style: context.bodyMedium,
                                  )
                                else
                                  Text(
                                    method['email'],
                                    style: context.bodyMedium,
                                  ),
                                if (method.containsKey('expiry'))
                                  Text(
                                    'Expires: ${method['expiry']}',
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
                          if (!method['isDefault'])
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  for (var m in paymentMethods) {
                                    m['isDefault'] = false;
                                  }
                                  paymentMethods[index]['isDefault'] = true;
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
                              // Edit payment method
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
                                paymentMethods.removeAt(index);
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
          ),

          // Add Payment Method Button
          Padding(
            padding: context.responsivePadding,
            child: SizedBox(
              width: double.infinity,
              height: context.formFieldHeight,
              child: OutlinedButton.icon(
                onPressed: () {
                  // Add new payment method
                },
                icon: Icon(
                  Icons.add,
                  size: context.responsiveIconSize(baseSize: 20),
                ),
                label: Text(
                  'Add New Payment Method',
                  style: context.bodyMedium,
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.orange.shade700,
                  side: BorderSide(color: Colors.orange.shade700),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.borderRadius),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: context.rh(2)),
        ],
      ),
    );
  }
}