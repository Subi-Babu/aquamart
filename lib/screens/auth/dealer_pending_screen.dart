import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/aquamart_logo.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';

class DealerPendingScreen extends StatelessWidget {
  const DealerPendingScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final isRejected = user.dealerStatus == DealerStatus.rejected;
    final auth = context.read<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const AquaMartBrandMark(
          height: 32,
          showRoleBadge: 'DEALER PORTAL',
          isDealer: true,
        ),
        actions: [
          TextButton.icon(
            onPressed: auth.signOut,
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Sign Out'),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (isRejected
                                ? AppColors.crimson
                                : AppColors.coralWarning)
                            .withValues(alpha: 0.14),
                      ),
                      child: Icon(
                        isRejected
                            ? Icons.cancel_outlined
                            : Icons.hourglass_top_rounded,
                        size: 46,
                        color: isRejected
                            ? AppColors.crimson
                            : AppColors.coralWarning,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isRejected
                          ? 'Dealer Application Declined'
                          : 'Dealer Approval Pending',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isRejected
                          ? 'Your wholesale application was declined by the AquaMart Admin. Contact support or sign in with a different account.'
                          : 'Your wholesale dealer account is syncing live with the AquaMart Admin Panel. As soon as Admin clicks Approve, wholesale pricing and bulk ordering will unlock automatically.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.dealerEmerald.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _InfoRow('Business', user.businessName ?? user.name),
                          _InfoRow('GSTIN', user.gstNumber ?? 'Pending'),
                          _InfoRow('City', user.city ?? 'India'),
                          _InfoRow('Email', user.email),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (!isRejected)
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.dealerEmerald,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Listening live for Firestore approval...',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.dealerEmerald,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
