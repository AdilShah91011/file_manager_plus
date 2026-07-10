import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class UpgradePremiumScreen extends StatelessWidget {
  const UpgradePremiumScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Overrides global bg to match the clean white surface in the image
      appBar: AppBar(
        title: const Text('Upgrade to Premium'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Subscription Section ---
            _buildPurchaseSection(
              title: 'Subscription',
              originalPrice: 'Rs 690',
              discountedPrice: 'Rs 270',
              description:
              'You will be charged Rs 270 yearly until you cancel your subscription. Previous charges will not be refunded when you cancel unless it is legally required.',
              onBuyPressed: () {
                // Handle yearly subscription purchase
              },
            ),

            const Divider(),

            // --- One-time Purchase Section ---
            _buildPurchaseSection(
              title: 'One-time purchase',
              originalPrice: 'Rs 3,350',
              discountedPrice: 'Rs 1,350',
              description: 'Buy premium features with one-time payment.',
              onBuyPressed: () {
                // Handle one-time purchase
              },
            ),

            const Divider(),

            // --- Premium Features Section ---
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: Text(
                'Premium Features',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w400, // Matches image weight
                ),
              ),
            ),

            // Feature: No ads
            _buildFeatureTile(
              icon: Icons.not_interested_outlined,
              title: 'No ads',
              subtitle: 'No ads are shown in the app',
            ),

            // Feature: Theme
            _buildFeatureTile(
              icon: Icons.palette_outlined,
              title: 'Theme',
              subtitle: 'Get dark theme',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPurchaseSection({
    required String title,
    required String originalPrice,
    required String discountedPrice,
    required String description,
    required VoidCallback onBuyPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 26,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    originalPrice,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 18,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    discountedPrice,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onBuyPressed,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2), // Matches crisp corners in image
                ),
              ),
              child: const Text(
                'BUY NOW',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: AppColors.textPrimary,
        size: 28,
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w400,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      tileColor: Colors.white,
    );
  }
}