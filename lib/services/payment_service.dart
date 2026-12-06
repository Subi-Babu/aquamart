import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';

class PaymentResult {
  const PaymentResult({
    required this.success,
    this.paymentId,
    this.methodLabel = 'Razorpay Test Card',
    this.errorMessage,
  });

  final bool success;
  final String? paymentId;
  final String methodLabel;
  final String? errorMessage;
}

class PaymentService {
  PaymentService._();
  static final PaymentService instance = PaymentService._();

  bool get _supportsNativeRazorpay =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<PaymentResult> startTestCheckout({
    required BuildContext context,
    required double amountInRupees,
    required String orderRef,
    required String customerName,
    required String email,
    required String phone,
    String description = 'AquaMart Order',
  }) async {
    if (_supportsNativeRazorpay && AppConfig.hasLiveRazorpayTestKey) {
      return _launchNativeRazorpay(
        amountInRupees: amountInRupees,
        orderRef: orderRef,
        customerName: customerName,
        email: email,
        phone: phone,
        description: description,
      );
    }

    return _showTestModeSheet(
      context: context,
      amountInRupees: amountInRupees,
      orderRef: orderRef,
      customerName: customerName,
      email: email,
      description: description,
    );
  }

  Future<PaymentResult> _launchNativeRazorpay({
    required double amountInRupees,
    required String orderRef,
    required String customerName,
    required String email,
    required String phone,
    required String description,
  }) async {
    final completer = Completer<PaymentResult>();
    final razorpay = Razorpay();

    void cleanup() => razorpay.clear();

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse res) {
      cleanup();
      if (!completer.isCompleted) {
        completer.complete(
          PaymentResult(
            success: true,
            paymentId: res.paymentId ?? 'pay_test_${DateTime.now().millisecondsSinceEpoch}',
            methodLabel: 'Razorpay Test Mode',
          ),
        );
      }
    });

    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse res) {
      cleanup();
      if (!completer.isCompleted) {
        completer.complete(
          PaymentResult(
            success: false,
            errorMessage: res.message ?? 'Payment cancelled or failed',
          ),
        );
      }
    });

    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse res) {
      cleanup();
      if (!completer.isCompleted) {
        completer.complete(
          PaymentResult(
            success: true,
            paymentId: 'pay_wallet_${DateTime.now().millisecondsSinceEpoch}',
            methodLabel: 'Razorpay ${res.walletName ?? "Wallet"}',
          ),
        );
      }
    });

    final options = {
      'key': AppConfig.razorpayTestKey,
      'amount': (amountInRupees * 100).round(),
      'currency': 'INR',
      'name': 'AquaMart',
      'description': '$description ($orderRef)',
      'prefill': {
        'contact': phone,
        'email': email,
        'name': customerName,
      },
      'theme': {'color': '#0A4D68'},
    };

    try {
      razorpay.open(options);
    } catch (e) {
      cleanup();
      return PaymentResult(success: false, errorMessage: e.toString());
    }

    return completer.future;
  }

  Future<PaymentResult> _showTestModeSheet({
    required BuildContext context,
    required double amountInRupees,
    required String orderRef,
    required String customerName,
    required String email,
    required String description,
  }) async {
    final result = await showModalBottomSheet<PaymentResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _RazorpayTestSheet(
        amountInRupees: amountInRupees,
        orderRef: orderRef,
        customerName: customerName,
        email: email,
        description: description,
      ),
    );
    return result ??
        const PaymentResult(
          success: false,
          errorMessage: 'Checkout dismissed by user',
        );
  }
}

class _RazorpayTestSheet extends StatefulWidget {
  const _RazorpayTestSheet({
    required this.amountInRupees,
    required this.orderRef,
    required this.customerName,
    required this.email,
    required this.description,
  });

  final double amountInRupees;
  final String orderRef;
  final String customerName;
  final String email;
  final String description;

  @override
  State<_RazorpayTestSheet> createState() => _RazorpayTestSheetState();
}

class _RazorpayTestSheetState extends State<_RazorpayTestSheet> {
  String _selectedMethod = 'Test Card •••• 1111';
  bool _processing = false;

  Future<void> _pay() async {
    setState(() => _processing = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final paymentId =
        'pay_rzp_test_${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
    Navigator.of(context).pop(
      PaymentResult(
        success: true,
        paymentId: paymentId,
        methodLabel: _selectedMethod,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.deepOcean, Color(0xFF0E7490)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Razorpay Checkout · TEST MODE',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        widget.description,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '₹${widget.amountInRupees.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Select Test Payment Instrument',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          const SizedBox(height: 10),
          for (final option in const [
            ('Test Card •••• 1111', 'Visa Test Card · Exp 12/28 · CVV 123', Icons.credit_card),
            ('success@razorpay', 'Razorpay Test UPI ID · Instant approval', Icons.qr_code_2),
            ('NetBanking Test', 'HDFC / SBI Test Sandbox Bank', Icons.account_balance),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _processing
                    ? null
                    : () => setState(() => _selectedMethod = option.$1),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _selectedMethod == option.$1
                          ? AppColors.vibrantCyan
                          : Colors.grey.withValues(alpha: 0.25),
                      width: _selectedMethod == option.$1 ? 1.8 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(option.$3, color: AppColors.vibrantCyan),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              option.$1,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              option.$2,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        _selectedMethod == option.$1
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: _selectedMethod == option.$1
                            ? AppColors.vibrantCyan
                            : Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _processing ? null : _pay,
              child: _processing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Pay ₹${widget.amountInRupees.toStringAsFixed(0)} (Test Mode)',
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
