import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/notification_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.isDealer = false});

  final bool isDealer;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();

    final accent = isDealer ? AppColors.dealerEmerald : AppColors.deepOcean;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: accent.withValues(alpha: 0.14),
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'A',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.businessName ?? user.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(user.email),
                      if (user.phone.isNotEmpty)
                        Text(
                          user.phone,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      if (isDealer && user.gstNumber != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              'Approved Dealer · GST ${user.gstNumber}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Referral Bonus System (+5 App Polish)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.card_giftcard, color: accent),
                    const SizedBox(width: 8),
                    const Text(
                      'Refer & Earn ₹500',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '₹${user.referralCredits.toStringAsFixed(0)} Credit',
                      style: const TextStyle(
                        color: AppColors.successGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Share your AquaMart referral code with friends or contractors. Both get ₹500 reward credit!',
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          user.referralCode,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            letterSpacing: 1.2,
                            color: accent,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy Code',
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: user.referralCode),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Referral code copied!'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded),
                      ),
                      IconButton(
                        tooltip: 'Share Code',
                        onPressed: () => Share.share(
                          'Upgrade to pure water with AquaMart! Use my referral code ${user.referralCode} for ₹500 off your first purifier.',
                        ),
                        icon: const Icon(Icons.share_outlined),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: SwitchListTile(
            secondary: Icon(
              themeProv.isDarkMode
                  ? Icons.dark_mode
                  : Icons.light_mode_outlined,
            ),
            title: const Text(
              'Dark Mode',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text('Switch between light and ocean-dark theme'),
            value: themeProv.isDarkMode,
            onChanged: (_) => themeProv.toggleTheme(),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Notification Activity (FCM · EmailJS · TextBee)',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ValueListenableBuilder(
          valueListenable: NotificationService.instance.notifications,
          builder: (context, list, _) {
            if (list.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Push, email, and SMS alerts for orders and approvals will appear here.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              );
            }
            return Column(
              children: [
                for (final n in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: accent.withValues(alpha: 0.14),
                          child: Icon(
                            n.channel.contains('Email')
                                ? Icons.email_outlined
                                : n.channel.contains('SMS')
                                    ? Icons.sms_outlined
                                    : Icons.notifications_active_outlined,
                            color: accent,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          n.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        subtitle: Text(
                          '${n.body}\n${n.channel} · ${DateFormat('hh:mm a').format(n.timestamp)}',
                        ),
                        isThreeLine: true,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: auth.signOut,
          icon: const Icon(Icons.logout, color: AppColors.crimson),
          label: const Text(
            'Sign Out',
            style: TextStyle(
              color: AppColors.crimson,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
