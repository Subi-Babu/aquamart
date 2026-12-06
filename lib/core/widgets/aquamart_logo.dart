import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AquaMartBrandMark extends StatelessWidget {
  const AquaMartBrandMark({
    super.key,
    this.height = 38,
    this.showRoleBadge,
    this.isDealer = false,
  });

  final double height;
  final String? showRoleBadge;
  final bool isDealer;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(
            'assets/ic_launcher_aquamart.jpg',
            height: height,
            width: height,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: height * 0.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
                children: [
                  TextSpan(
                    text: 'Aqua',
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.deepOcean,
                    ),
                  ),
                  TextSpan(
                    text: 'Mart',
                    style: TextStyle(
                      color: isDealer
                          ? AppColors.dealerAccent
                          : AppColors.vibrantCyan,
                    ),
                  ),
                ],
              ),
            ),
            if (showRoleBadge != null)
              Container(
                margin: const EdgeInsets.only(top: 1),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: (isDealer
                          ? AppColors.dealerEmerald
                          : AppColors.vibrantCyan)
                      .withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  showRoleBadge!,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: isDealer
                        ? (isDark
                            ? AppColors.dealerAccent
                            : AppColors.dealerEmerald)
                        : (isDark
                            ? AppColors.vibrantCyan
                            : AppColors.deepOcean),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class AquaMartLogoBanner extends StatelessWidget {
  const AquaMartLogoBanner({super.key, this.height = 72});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepOcean.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Image.asset(
        'assets/aquamart_logo.jpg',
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}
