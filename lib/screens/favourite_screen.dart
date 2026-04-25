import 'package:ecommerceapp/ui_helper/responsive_extension.dart';
import 'package:flutter/material.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Favorites',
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
      body: GridView.builder(
        padding: context.responsivePadding,
        physics: context.scrollPhysics,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: context.gridCount,
          childAspectRatio: 0.65,
          crossAxisSpacing: context.rw(3),
          mainAxisSpacing: context.rh(2),
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          return Container(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image with favorite icon
                Expanded(
                  flex: 3,
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(context.borderRadius),
                        ),
                        child: Image.network(
                          'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=500',
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: context.rh(1),
                        right: context.rw(2),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 5,
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.favorite,
                              color: Colors.red,
                              size: context.responsiveIconSize(baseSize: 20),
                            ),
                            onPressed: () {
                              // Remove from favorites
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Details
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: EdgeInsets.all(context.rw(2)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Margherita Pizza',
                              style: context.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: context.rh(0.5)),
                            Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  size: context.responsiveIconSize(baseSize: 12),
                                  color: Colors.amber,
                                ),
                                SizedBox(width: context.rw(0.5)),
                                Text(
                                  '4.5',
                                  style: context.bodySmall,
                                ),
                                SizedBox(width: context.rw(2)),
                                Icon(
                                  Icons.access_time,
                                  size: context.responsiveIconSize(baseSize: 12),
                                  color: Colors.grey,
                                ),
                                SizedBox(width: context.rw(0.5)),
                                Text(
                                  '20 min',
                                  style: context.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '\$12.99',
                              style: context.titleSmall.copyWith(
                                color: Colors.orange.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.add_shopping_cart,
                                  size: context.responsiveIconSize(baseSize: 18),
                                  color: Colors.orange.shade700,
                                ),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Added to cart'),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}