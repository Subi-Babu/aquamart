import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/image_lightbox.dart';
import '../../models/product.dart';
import '../../providers/cart_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.isDealer,
  });

  final Product product;
  final bool isDealer;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late int _quantity;

  @override
  void initState() {
    super.initState();
    _quantity = widget.isDealer ? widget.product.moq : 1;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final cart = context.read<CartProvider>();
    final unitPrice =
        widget.isDealer ? p.wholesalePriceForQty(_quantity) : p.retailPrice;
    final accent =
        widget.isDealer ? AppColors.dealerEmerald : AppColors.deepOcean;

    return Scaffold(
      appBar: AppBar(
        title: Text(p.sku),
        actions: [
          IconButton(
            tooltip: 'Zoom Product Image',
            onPressed: () => ImageLightboxDialog.show(
              context,
              imageAsset: p.imageAsset,
              title: p.name,
              heroTag: 'prod_${p.id}',
            ),
            icon: const Icon(Icons.zoom_in),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => ImageLightboxDialog.show(
                context,
                imageAsset: p.imageAsset,
                title: p.name,
                heroTag: 'prod_${p.id}',
              ),
              child: Stack(
                children: [
                  Hero(
                    tag: 'prod_${p.id}',
                    child: Container(
                      height: 300,
                      width: double.infinity,
                      color: Colors.white,
                      child: Image.asset(
                        p.imageAsset,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.pinch, color: Colors.white, size: 15),
                          SizedBox(width: 5),
                          Text(
                            'Tap to Zoom',
                            style: TextStyle(color: Colors.white, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.isDealer
                              ? 'WHOLESALE · ${p.dealerMarginPercent}% MARGIN'
                              : p.category.label.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '${p.rating} (${p.reviewCount} reviews)',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    p.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${unitPrice.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          widget.isDealer
                              ? 'Retail ₹${p.retailPrice.toStringAsFixed(0)}'
                              : 'MRP ₹${p.mrp.toStringAsFixed(0)}',
                          style: const TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (widget.isDealer) ...[
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '/ unit (MOQ ${p.moq})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.dealerEmerald,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (widget.isDealer) ...[
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Volume Tier Pricing',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _TierChip(
                                  label: '${p.moq}+ units',
                                  price: p.wholesalePrice,
                                  active: _quantity < p.moq * 2,
                                  onTap: () => setState(() => _quantity = p.moq),
                                ),
                                _TierChip(
                                  label: '${p.moq * 2}+ (-5%)',
                                  price: p.wholesalePriceForQty(p.moq * 2),
                                  active: _quantity >= p.moq * 2 &&
                                      _quantity < p.moq * 4,
                                  onTap: () =>
                                      setState(() => _quantity = p.moq * 2),
                                ),
                                _TierChip(
                                  label: '${p.moq * 4}+ (-10%)',
                                  price: p.wholesalePriceForQty(p.moq * 4),
                                  active: _quantity >= p.moq * 4,
                                  onTap: () =>
                                      setState(() => _quantity = p.moq * 4),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Text(
                    'Key Specifications',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: p.specs
                        .map(
                          (s) => Chip(
                            label: Text(s, style: const TextStyle(fontSize: 12)),
                            side: BorderSide(
                              color: accent.withValues(alpha: 0.25),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Overview',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    p.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            border: Border(
              top: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
            ),
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        final min = widget.isDealer ? p.moq : 1;
                        if (_quantity > min) {
                          setState(() => _quantity -= 1);
                        }
                      },
                      icon: const Icon(Icons.remove, size: 18),
                    ),
                    Text(
                      '$_quantity',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _quantity += 1),
                      icon: const Icon(Icons.add, size: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    cart.addItem(
                      p,
                      isDealer: widget.isDealer,
                      quantity: _quantity,
                    );
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Added $_quantity × ${p.name} to ${widget.isDealer ? "Bulk Quote Cart" : "Cart"}',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: accent),
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: Text(
                    'Add · ₹${(unitPrice * _quantity).toStringAsFixed(0)}',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TierChip extends StatelessWidget {
  const _TierChip({
    required this.label,
    required this.price,
    required this.active,
    required this.onTap,
  });

  final String label;
  final double price;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? AppColors.dealerEmerald.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active
                ? AppColors.dealerEmerald
                : Colors.grey.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
            Text(
              '₹${price.toStringAsFixed(0)}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.dealerEmerald,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
