import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';

/// Single clean switch button to toggle between Buyer and Seller login.
class AuthRoleSwitchButton extends StatelessWidget {
  final bool isBuyer;
  final VoidCallback onPressed;

  const AuthRoleSwitchButton({
    super.key,
    required this.isBuyer,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final String label = isBuyer ? 'Login as Seller' : 'Login as Buyer';
    final IconData icon = isBuyer ? Icons.storefront_outlined : Icons.shopping_bag_outlined;

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18, color: AppColors.primaryPurple),
      label: Text(
        label,
        style: AppTextStyles.semiBold.copyWith(
          fontSize: 14,
          color: AppColors.primaryPurple,
        ),
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 46),
        side: const BorderSide(color: AppColors.border, width: 1.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        backgroundColor: AppColors.lightBackground,
      ),
    );
  }
}
