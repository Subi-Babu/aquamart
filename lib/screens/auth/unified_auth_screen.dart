import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/aquamart_logo.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';

class UnifiedAuthScreen extends StatefulWidget {
  const UnifiedAuthScreen({super.key});

  @override
  State<UnifiedAuthScreen> createState() => _UnifiedAuthScreenState();
}

class _UnifiedAuthScreenState extends State<UnifiedAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _businessCtrl = TextEditingController();
  final _gstCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _referralCtrl = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;
  UserRole _selectedRole = UserRole.customer;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _businessCtrl.dispose();
    _gstCtrl.dispose();
    _cityCtrl.dispose();
    _referralCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();

    if (_isSignUp) {
      await auth.signUp(
        name: _nameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        phone: _phoneCtrl.text,
        role: _selectedRole,
        businessName: _businessCtrl.text,
        gstNumber: _gstCtrl.text,
        city: _cityCtrl.text,
        appliedReferralCode: _referralCtrl.text,
      );
    } else {
      await auth.signIn(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const AquaMartBrandMark(
                        height: 40,
                        showRoleBadge: 'UNIFIED PORTAL',
                      ),
                      IconButton.outlined(
                        tooltip: 'Toggle Dark Mode',
                        onPressed: themeProv.toggleTheme,
                        icon: Icon(
                          themeProv.isDarkMode
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Center(child: AquaMartLogoBanner(height: 64)),
                  const SizedBox(height: 18),
                  Text(
                    _isSignUp
                        ? 'Create Your AquaMart Account'
                        : 'One Login for Customer & Dealer',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isSignUp
                        ? 'Choose Customer for retail purifiers & service, or Dealer for wholesale bulk rates.'
                        : 'Sign in once — AquaMart automatically routes you to Customer or Dealer mode.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark ? Colors.white70 : Colors.blueGrey[600],
                        ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCard
                          : AppColors.deepOcean.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SegmentButton(
                            label: 'Sign In',
                            selected: !_isSignUp,
                            onTap: () {
                              auth.clearError();
                              setState(() => _isSignUp = false);
                            },
                          ),
                        ),
                        Expanded(
                          child: _SegmentButton(
                            label: 'Register',
                            selected: _isSignUp,
                            onTap: () {
                              auth.clearError();
                              setState(() => _isSignUp = true);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_isSignUp) ...[
                              const Text(
                                'Account Section',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: _RoleOptionCard(
                                      title: 'Customer',
                                      subtitle: 'Retail & Service',
                                      icon: Icons.water_drop_outlined,
                                      selected:
                                          _selectedRole == UserRole.customer,
                                      accent: AppColors.vibrantCyan,
                                      onTap: () => setState(
                                        () => _selectedRole = UserRole.customer,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _RoleOptionCard(
                                      title: 'Dealer',
                                      subtitle: 'Wholesale Bulk',
                                      icon: Icons.storefront_outlined,
                                      selected:
                                          _selectedRole == UserRole.dealer,
                                      accent: AppColors.dealerEmerald,
                                      onTap: () => setState(
                                        () => _selectedRole = UserRole.dealer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _nameCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Full Name',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (v) =>
                                    v == null || v.trim().length < 2
                                        ? 'Enter your name'
                                        : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _phoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'Mobile Number (SMS Alerts)',
                                  hintText: '+91 9876543210',
                                  prefixIcon: Icon(Icons.phone_outlined),
                                ),
                                validator: (v) =>
                                    v == null || v.trim().length < 8
                                        ? 'Enter a valid phone number'
                                        : null,
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (v) =>
                                  v == null || !v.contains('@')
                                      ? 'Enter a valid email'
                                      : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordCtrl,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (v) => v == null || v.length < 6
                                  ? 'Minimum 6 characters'
                                  : null,
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeInOut,
                              child: _isSignUp &&
                                      _selectedRole == UserRole.dealer
                                  ? Column(
                                      children: [
                                        const SizedBox(height: 12),
                                        TextFormField(
                                          controller: _businessCtrl,
                                          decoration: const InputDecoration(
                                            labelText: 'Business / Agency Name',
                                            prefixIcon:
                                                Icon(Icons.business_outlined),
                                          ),
                                          validator: (v) =>
                                              v == null || v.trim().isEmpty
                                                  ? 'Enter business name'
                                                  : null,
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: TextFormField(
                                                controller: _gstCtrl,
                                                decoration:
                                                    const InputDecoration(
                                                  labelText: 'GSTIN / License',
                                                ),
                                                validator: (v) => v == null ||
                                                        v.trim().isEmpty
                                                    ? 'Required'
                                                    : null,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: TextFormField(
                                                controller: _cityCtrl,
                                                decoration:
                                                    const InputDecoration(
                                                  labelText: 'City',
                                                ),
                                                validator: (v) => v == null ||
                                                        v.trim().isEmpty
                                                    ? 'Required'
                                                    : null,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: AppColors.dealerEmerald
                                                .withValues(alpha: 0.1),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: const Row(
                                            children: [
                                              Icon(
                                                Icons.verified_user_outlined,
                                                size: 18,
                                                color: AppColors.dealerEmerald,
                                              ),
                                              SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  'Dealer accounts require quick Admin approval before wholesale pricing unlocks.',
                                                  style: TextStyle(fontSize: 12),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            if (_isSignUp) ...[
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _referralCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Referral Code (Optional · ₹500 Credit)',
                                  prefixIcon: Icon(Icons.card_giftcard_outlined),
                                ),
                              ),
                            ],
                            if (auth.error != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.crimson.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  auth.error!,
                                  style: const TextStyle(
                                    color: AppColors.crimson,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: auth.isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isSignUp &&
                                        _selectedRole == UserRole.dealer
                                    ? AppColors.dealerEmerald
                                    : null,
                              ),
                              child: auth.isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      _isSignUp
                                          ? (_selectedRole == UserRole.dealer
                                              ? 'Submit Dealer Application'
                                              : 'Create Customer Account')
                                          : 'Sign In to AquaMart',
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Quick Demo Access (Live Firebase Sync)',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: auth.isLoading
                              ? null
                              : () => auth.signInDemo(role: UserRole.customer),
                          icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                          label: const Text('Customer Demo'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: auth.isLoading
                              ? null
                              : () => auth.signInDemo(role: UserRole.dealer),
                          icon: const Icon(Icons.storefront_outlined, size: 18),
                          label: const Text('Dealer Demo'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.dealerEmerald,
                          ),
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
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? AppColors.deepOcean : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected
                ? (isDark ? Colors.white : AppColors.deepOcean)
                : Colors.grey,
          ),
        ),
      ),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? accent : Colors.grey.withValues(alpha: 0.28),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? accent : Colors.grey),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: selected ? accent : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
