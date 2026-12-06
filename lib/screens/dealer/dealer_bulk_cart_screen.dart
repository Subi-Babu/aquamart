import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../services/location_service.dart';
import '../../services/payment_service.dart';
import '../customer/cart_checkout_screen.dart';
import '../customer/osm_address_picker.dart';

class DealerBulkCartScreen extends StatefulWidget {
  const DealerBulkCartScreen({super.key});

  @override
  State<DealerBulkCartScreen> createState() => _DealerBulkCartScreenState();
}

class _DealerBulkCartScreenState extends State<DealerBulkCartScreen> {
  final _warehouseCtrl = TextEditingController(
    text: 'Peenya Industrial Estate Phase 2, Bengaluru',
  );
  final _notesCtrl = TextEditingController();
  LatLng _point = LocationService.defaultLocation;

  @override
  void dispose() {
    _warehouseCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickWarehouseOnMap() async {
    final picked = await Navigator.of(context).push<PickedAddress>(
      MaterialPageRoute(
        builder: (_) => OsmAddressPickerScreen(initialPoint: _point),
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _point = picked.point;
        _warehouseCtrl.text = picked.address;
      });
    }
  }

  Future<void> _placeBulkOrder() async {
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final orderProv = context.read<OrderProvider>();
    final user = auth.user;
    if (user == null) return;

    final items = cart.itemsFor(isDealer: true);
    if (items.isEmpty) return;

    final grandTotal = cart.grandTotalFor(isDealer: true);
    final payment = await PaymentService.instance.startTestCheckout(
      context: context,
      amountInRupees: grandTotal,
      orderRef: 'BLK-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      customerName: user.businessName ?? user.name,
      email: user.email,
      phone: user.phone,
      description: 'AquaMart Wholesale Bulk Order',
    );

    if (!payment.success || !mounted) return;

    final order = await orderProv.submitOrder(
      user: user,
      items: items,
      totalAmount: grandTotal,
      paymentId: payment.paymentId ?? 'pay_test_bulk',
      paymentMethod: payment.methodLabel,
      deliveryAddress: _warehouseCtrl.text.trim(),
      latitude: _point.latitude,
      longitude: _point.longitude,
      isDealerOrder: true,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    cart.clear(isDealer: true);
    _notesCtrl.clear();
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
    final items = cart.itemsFor(isDealer: true);

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_shipping_outlined,
                size: 64,
                color: AppColors.dealerEmerald.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 14),
              const Text(
                'Bulk Quote Cart is Empty',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text(
                'Add MOQ lots from the Wholesale Catalog to generate an instant GST bulk order.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final subtotal = cart.subtotalFor(isDealer: true);
    final gst = cart.gstFor(isDealer: true);
    final grandTotal = cart.grandTotalFor(isDealer: true);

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
                        width: 66,
                        height: 66,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.product.sku} · ${item.product.name}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₹${item.unitPrice.toStringAsFixed(0)}/u × ${item.quantity} = ₹${item.lineTotal.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: AppColors.dealerEmerald,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => cart.updateQuantity(
                                item.product.id,
                                item.quantity - item.product.moq,
                                isDealer: true,
                              ),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text(
                              '${item.quantity}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            IconButton(
                              onPressed: () => cart.updateQuantity(
                                item.product.id,
                                item.quantity + item.product.moq,
                                isDealer: true,
                              ),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                        Text(
                          'Step: ${item.product.moq}',
                          style: Theme.of(context).textTheme.bodySmall,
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
                    const Icon(
                      Icons.warehouse_outlined,
                      color: AppColors.dealerEmerald,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Warehouse / Dispatch Location',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _pickWarehouseOnMap,
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text('Pick Map'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _warehouseCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Warehouse Address',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'PO Number / Transport Notes (Optional)',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'B2B GST Invoice (${user?.gstNumber ?? "Pending GST"})',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                _Row('Wholesale Subtotal (${cart.itemCountFor(isDealer: true)} units)',
                    '₹${subtotal.toStringAsFixed(0)}'),
                _Row('GST (18% Input Credit)', '₹${gst.toStringAsFixed(0)}'),
                const _Row('Pallet Freight', 'FREE (Dealer Tier)'),
                const Divider(height: 20),
                _Row(
                  'Net Bulk Payable',
                  '₹${grandTotal.toStringAsFixed(0)}',
                  highlight: true,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: orderProv.isPlacing ? null : _placeBulkOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.dealerEmerald,
                    ),
                    icon: const Icon(Icons.lock_outline),
                    label: Text(
                      orderProv.isPlacing
                          ? 'Placing Bulk Order...'
                          : 'Place Bulk Order · ₹${grandTotal.toStringAsFixed(0)}',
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

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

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
              fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
              fontSize: highlight ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: highlight ? 18 : 14,
              color: highlight ? AppColors.dealerEmerald : null,
            ),
          ),
        ],
      ),
    );
  }
}
