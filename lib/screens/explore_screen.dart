import 'package:ecommerceapp/ui_helper/responsive_extension.dart';
import 'package:flutter/material.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade50,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.explore_outlined,
              size: context.rw(20),
              color: Colors.grey.shade300,
            ),
            SizedBox(height: context.rh(2)),
            Text(
              'Explore Restaurants',
              style: context.headlineSmall.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: context.rh(1)),
            Text(
              'Discover new restaurants and cuisines',
              style: context.bodyMedium.copyWith(
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}