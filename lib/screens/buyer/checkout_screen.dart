import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../common/order_detail_screen.dart';

/// "Place Order" and "Payment modes". Payment goes through a gateway in a
/// real deployment (Razorpay, PhonePe...); here it is simulated.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.product, this.offer});
  final Product product;
  final Offer? offer;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late double _qty;
  String _payment = 'upi';
  int _slot = 0;
  bool _placing = false;

  static const _slots = ['Tomorrow, 7-10 am', 'Tomorrow, 10 am-1 pm', 'Tomorrow, 4-7 pm'];

  @override
  void initState() {
    super.initState();
    final offer = widget.offer;
    _qty = offer?.quantityKg ?? (widget.product.quantityKg < 10 ? widget.product.quantityKg : 10);
  }

  double get _pricePerKg => widget.offer?.offeredPerKg ?? widget.product.pricePerKg;

  Future<void> _place() async {
    final state = context.read<AppState>();
    setState(() => _placing = true);
    try {
      if (_payment != 'cod') {
        final ok = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => _GatewayDialog(amount: _itemTotal + _delivery, method: _payment),
        );
        if (ok != true) {
          setState(() => _placing = false);
          return;
        }
      }
      final order = await state.market.placeOrder(
        buyer: state.user!,
        product: widget.product,
        quantityKg: _qty,
        pricePerKg: _pricePerKg,
        deliveryFee: _delivery,
        paymentMethod: _payment,
        deliverySlot: _slots[_slot],
        offer: widget.offer,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: FL.accept, size: 56),
          title: Text(tr('Order placed!')),
          content: Text(tr('{farmer} will confirm soon. Delivery: {slot}.')
              .replaceAll('{farmer}', widget.product.farmerName)
              .replaceAll('{slot}', tr(_slots[_slot]))),
          actions: [FilledButton(onPressed: () => Navigator.pop(c), child: Text(tr('Track order')))],
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: order.id)),
      );
    } catch (e) {
      if (mounted) {
        toast(context, '${tr('Could not place the order')}: $e');
        setState(() => _placing = false);
      }
    }
  }

  double get _itemTotal => _qty * _pricePerKg;
  double get _delivery => AppConfig.deliveryFee(_qty);

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final user = context.watch<AppState>().user!;
    final crop = cropFor(p.cropKey);
    final maxQty = p.quantityKg;
    final negotiated = widget.offer != null;
    return Scaffold(
      appBar: FarmlinkAppBar(title: tr('Place Order')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: FL.card(),
            child: Row(children: [
              ProductImage(cropKey: p.cropKey, photoBase64: p.photoBase64, size: 64),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(crop.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  Text('${p.farmerName} • ${p.farmerArea}', style: const TextStyle(color: FL.muted, fontSize: 13)),
                  Text(
                    negotiated
                        ? '${tr('Negotiated price')}: ${rupees(_pricePerKg, decimals: 1)}/kg'
                        : '${rupees(_pricePerKg)}/kg',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: FL.green),
                  ),
                ]),
              ),
            ]),
          ),
          SectionTitle(tr('Quantity')),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: FL.card(),
            child: Row(children: [
              IconButton.filledTonal(
                onPressed: negotiated || _qty <= 1
                    ? null
                    : () => setState(() => _qty = (_qty - 5).clamp(1, maxQty).toDouble()),
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: InkWell(
                  onTap: negotiated
                      ? null
                      : () async {
                          final v = await askNumber(context, title: tr('Quantity'), initial: _qty, suffix: 'kg');
                          if (v != null && v > 0) setState(() => _qty = v.clamp(0.5, maxQty).toDouble());
                        },
                  child: Column(children: [
                    Text(kg(_qty),
                        textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                    Text('${tr('max')} ${kg(maxQty)}', style: const TextStyle(fontSize: 11, color: FL.muted)),
                  ]),
                ),
              ),
              IconButton.filledTonal(
                onPressed: negotiated || _qty >= maxQty
                    ? null
                    : () => setState(() => _qty = (_qty + 5).clamp(1, maxQty).toDouble()),
                icon: const Icon(Icons.add),
              ),
            ]),
          ),
          SectionTitle(tr('Delivery')),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: FL.card(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.place_outlined, color: FL.green),
                const SizedBox(width: 8),
                Expanded(
                    child: Text('${user.name}, ${user.area}', style: const TextStyle(fontWeight: FontWeight.w600))),
              ]),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (var i = 0; i < _slots.length; i++)
                    ChoiceChip(
                        label: Text(tr(_slots[i])), selected: _slot == i, onSelected: (_) => setState(() => _slot = i)),
                ],
              ),
              const SizedBox(height: 6),
              Text(tr('Picked fresh from the farm and delivered within 24 hours.'),
                  style: const TextStyle(fontSize: 12, color: FL.muted)),
            ]),
          ),
          SectionTitle(tr('Payment modes')),
          Container(
            decoration: FL.card(),
            child: Material(
              type: MaterialType.transparency,
              child: RadioGroup<String>(
                groupValue: _payment,
                onChanged: (v) => setState(() => _payment = v ?? 'upi'),
                child: Column(children: [
                  _payTile('upi', Icons.qr_code_2, tr('UPI'), tr('Google Pay, PhonePe, Paytm, BHIM')),
                  const Divider(height: 1),
                  _payTile('card', Icons.credit_card, tr('Debit / credit card'), tr('Visa, Mastercard, RuPay')),
                  const Divider(height: 1),
                  _payTile('cod', Icons.payments_outlined, tr('Cash on delivery'), tr('Pay the delivery partner')),
                ]),
              ),
            ),
          ),
          SectionTitle(tr('Bill summary')),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: FL.card(),
            child: Column(children: [
              _bill(
                  '${tr('Items')} (${kg(_qty)} × ${rupees(_pricePerKg, decimals: _pricePerKg == _pricePerKg.roundToDouble() ? 0 : 1)})',
                  rupees(_itemTotal)),
              _bill(tr('Doorstep delivery'), rupees(_delivery)),
              const Divider(),
              _bill(tr('To pay'), rupees(_itemTotal + _delivery), bold: true),
              const SizedBox(height: 6),
              Text(
                tr('You save about {amount} compared with the local market.')
                    .replaceAll('{amount}', rupees((crop.retailRate - _pricePerKg).clamp(0, 9999) * _qty)),
                style: const TextStyle(color: FL.accept, fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.lock_outline, size: 16, color: FL.muted),
            const SizedBox(width: 6),
            Expanded(
                child: Text(tr('Secure payment through a trusted gateway. The farmer gets the full amount.'),
                    style: const TextStyle(fontSize: 12, color: FL.muted))),
          ]),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _placing || _qty <= 0 || _qty > maxQty ? null : _place,
            child: _placing
                ? const SizedBox(
                    width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : Text(_payment == 'cod'
                    ? '${tr('Place order')} • ${rupees(_itemTotal + _delivery)}'
                    : '${tr('Pay')} ${rupees(_itemTotal + _delivery)} ${tr('& place order')}'),
          ),
        ],
      ),
    );
  }

  Widget _payTile(String value, IconData icon, String title, String subtitle) => RadioListTile<String>(
        value: value,
        secondary: Icon(icon, color: FL.green),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      );

  Widget _bill(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(
              child: Text(label,
                  style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500, fontSize: bold ? 17 : 14))),
          Text(value, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600, fontSize: bold ? 17 : 14)),
        ]),
      );
}

/// Stands in for the payment gateway's screen. No card or UPI details are collected.
class _GatewayDialog extends StatefulWidget {
  const _GatewayDialog({required this.amount, required this.method});
  final double amount;
  final String method;

  @override
  State<_GatewayDialog> createState() => _GatewayDialogState();
}

class _GatewayDialogState extends State<_GatewayDialog> {
  bool _paying = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.verified_user_outlined, color: FL.green, size: 40),
      title: Text(tr('Secure payment')),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(rupees(widget.amount), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(widget.method == 'upi' ? tr('Pay with your UPI app') : tr('Pay with your card')),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: FL.card(color: FL.analytics, radius: 14),
          child: Text(
            tr('Demo gateway: no money moves. Connect Razorpay or another gateway before going live.'),
            style: const TextStyle(fontSize: 12, height: 1.35),
          ),
        ),
        if (_paying) const Padding(padding: EdgeInsets.only(top: 16), child: LinearProgressIndicator()),
      ]),
      actions: [
        TextButton(onPressed: _paying ? null : () => Navigator.pop(context, false), child: Text(tr('Cancel'))),
        FilledButton(
          onPressed: _paying
              ? null
              : () async {
                  setState(() => _paying = true);
                  await Future<void>.delayed(const Duration(milliseconds: 1400));
                  if (context.mounted) Navigator.pop(context, true);
                },
          child: Text(tr('Pay now')),
        ),
      ],
    );
  }
}
