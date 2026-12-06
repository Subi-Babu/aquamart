import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../services/location_service.dart';
import '../../services/payment_service.dart';
import 'osm_address_picker.dart';

class CartCheckoutScreen extends StatefulWidget {
  const CartCheckoutScreen({super.key});

  @override
  State<CartCheckoutScreen> createState() => _CartCheckoutScreenState();
}

class _CartCheckoutScreenState extends State<CartCheckoutScreen> {
  final _addressCtrl = TextEditingController(
    text: 'MG Road, Bengaluru, Karnataka 560001',
  );
  LatLng _point = LocationService.defaultLocation;
  bool _applyReferralCredit = false;

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickOnMap() async {
    final picked = await Navigator.of(context).push<PickedAddress>(
      MaterialPageRoute(
        builder: (_) => OsmAddressPickerScreen(initialPoint: _point),
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _point = picked.point;
        _addressCtrl.text = picked.address;
      });
    }
  }

  Future<void> _checkout() async {
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final orderProv = context.read<OrderProvider>();
    final user = auth.user;
    if (user == null) return;

    final items = cart.itemsFor(isDealer: false);
    if (items.isEmpty) return;

    final subtotal = cart.subtotalFor(isDealer: false);
    final discount = _applyReferralCredit && user.referralCredits >= 250
        ? 250.0
        : 0.0;
    final payable = (subtotal - discount).clamp(1, double.infinity).toDouble();

    final payment = await PaymentService.instance.startTestCheckout(
      context: context,
      amountInRupees: payable,
      orderRef: 'AQM-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      customerName: user.name,
      email: user.email,
      phone: user.phone,
      description: 'AquaMart Retail Order (${items.length} items)',
    );

    if (!payment.success || !mounted) {
      if (payment.errorMessage != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(payment.errorMessage!)),
        );
      }
      return;
    }

    final order = await orderProv.submitOrder(
      user: user,
      items: items,
      totalAmount: payable,
      paymentId: payment.paymentId ?? 'pay_test',
      paymentMethod: payment.methodLabel,
      deliveryAddress: _addressCtrl.text.trim(),
      latitude: _point.latitude,
      longitude: _point.longitude,
      isDealerOrder: false,
    );

    cart.clear(isDealer: false);
    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderSuccessScreen(order: order),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final orderProv = context.watch<OrderProvider>();
    final user = context.watch<AuthProvider>().user;
    final items = cart.itemsFor(isDealer: false);

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.shopping_cart_outlined,
                size: 64,
                color: AppColors.vibrantCyan.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 14),
              const Text(
                'Your AquaMart Cart is Empty',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Browse 55+ purifiers, dispensers, pumps, filters & spares in Catalog.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    final subtotal = cart.subtotalFor(isDealer: false);
    final credit =
        _applyReferralCredit && (user?.referralCredits ?? 0) >= 250 ? 250.0 : 0.0;
    final payable = (subtotal - credit).clamp(1, double.infinity).toDouble();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        item.product.imageAsset,
                        width: 68,
                        height: 68,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₹${item.unitPrice.toStringAsFixed(0)} × ${item.quantity} = ₹${item.lineTotal.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: AppColors.vibrantCyan,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => cart.updateQuantity(
                            item.product.id,
                            item.quantity - 1,
                            isDealer: false,
                          ),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '${item.quantity}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        IconButton(
                          onPressed: () => cart.updateQuantity(
                            item.product.id,
                            item.quantity + 1,
                            isDealer: false,
                          ),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        color: AppColors.vibrantCyan),
                    const SizedBox(width: 6),
                    const Text(
                      'Delivery Address',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _pickOnMap,
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text('Pick on Map'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _addressCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Full street address & landmark',
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pinned GPS: ${_point.latitude.toStringAsFixed(4)}, ${_point.longitude.toStringAsFixed(4)} (OpenStreetMap)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        if ((user?.referralCredits ?? 0) >= 250)
          Card(
            child: SwitchListTile(
              title: const Text(
                'Apply ₹250 Referral Reward',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                'Available wallet balance: ₹${user!.referralCredits.toStringAsFixed(0)}',
              ),
              value: _applyReferralCredit,
              onChanged: (v) => setState(() => _applyReferralCredit = v),
            ),
          ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SummaryRow('Items Subtotal', '₹${subtotal.toStringAsFixed(0)}'),
                const _SummaryRow('Installation & Delivery', 'FREE'),
                if (credit > 0)
                  _SummaryRow('Referral Discount', '-₹${credit.toStringAsFixed(0)}'),
                const Divider(height: 20),
                _SummaryRow(
                  'Total Payable',
                  '₹${payable.toStringAsFixed(0)}',
                  bold: true,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: orderProv.isPlacing ? null : _checkout,
                    icon: const Icon(Icons.lock_outline),
                    label: Text(
                      orderProv.isPlacing
                          ? 'Syncing Order...'
                          : 'Pay ₹${payable.toStringAsFixed(0)} · Razorpay Test',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              fontSize: bold ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: bold ? 18 : 14,
              color: bold ? AppColors.vibrantCyan : null,
            ),
          ),
        ],
      ),
    );
  }
}

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Confirmed')),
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
                        color: AppColors.successGreen.withValues(alpha: 0.14),
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        size: 56,
                        color: AppColors.successGreen,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      order.isDealerOrder
                          ? 'Wholesale Bulk Order Placed!'
                          : 'Order Placed Successfully!',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Synced live with Firebase Firestore & AquaMart Admin Panel.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.vibrantCyan.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DetailLine('Order ID', order.id),
                          _DetailLine('Payment ID', order.paymentId),
                          _DetailLine('Method', order.paymentMethod),
                          _DetailLine(
                            'Total Paid',
                            '₹${order.totalAmount.toStringAsFixed(0)}',
                          ),
                          _DetailLine('Units', '${order.totalUnits} items'),
                          _DetailLine('Alerts', 'FCM Push · EmailJS · TextBee SMS'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Back to App'),
                      ),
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

class _DetailLine extends StatelessWidget {
  const _DetailLine(this.k, this.v);
  final String k;
  final String v;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(
              k,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
