import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../services/pricing_service.dart';
import '../../services/quality_service.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';

/// Pick a photo with the camera, falling back to the gallery where there is
/// no camera (desktop, some browsers). Returns a compressed JPEG.
Future<Uint8List?> capturePhoto(BuildContext context, {bool camera = true}) async {
  final picker = ImagePicker();
  XFile? file;
  try {
    file = await picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 720,
      imageQuality: 60,
    );
  } catch (_) {
    if (camera) {
      file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 720, imageQuality: 60);
    }
  }
  return file?.readAsBytes();
}

/// The deck's "Add product" flow: select the product, enter the quantity,
/// capture a live photo, single vegetable or all in the bunch.
/// Adds the AI quality check and smart pricing on top.
class AddProductScreen extends StatefulWidget {
  const AddProductScreen({
    super.key,
    this.existing,
    this.embedded = false,
    this.onSaved,
    this.initialPhoto,
    this.initialQuality,
  });

  final Product? existing;
  final bool embedded;
  final VoidCallback? onSaved;
  final Uint8List? initialPhoto;
  final QualityResult? initialQuality;

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _qty = TextEditingController();
  final _price = TextEditingController();
  final _desc = TextEditingController();
  String? _crop;
  String _unit = 'single';
  Uint8List? _photo;
  String? _existingPhoto;
  QualityResult? _quality;
  int _harvestDaysAgo = 0;
  bool _checking = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    if (p != null) {
      _crop = p.cropKey;
      _unit = p.unitType;
      _qty.text = _fmt(p.quantityKg);
      _price.text = _fmt(p.pricePerKg);
      _desc.text = p.description;
      _existingPhoto = p.photoBase64;
      if (p.harvestedAt != null) {
        _harvestDaysAgo =
            DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(p.harvestedAt!)).inDays.clamp(0, 3).toInt();
      }
    }
    _photo = widget.initialPhoto;
    _quality = widget.initialQuality;
    if (_quality?.cropKey != null) _crop ??= _quality!.cropKey;
  }

  @override
  void dispose() {
    _qty.dispose();
    _price.dispose();
    _desc.dispose();
    super.dispose();
  }

  String _fmt(double v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v';

  String get _grade => _quality?.grade ?? widget.existing?.grade ?? '';

  Future<void> _takePhoto({bool camera = true}) async {
    final bytes = await capturePhoto(context, camera: camera);
    if (bytes == null) return;
    setState(() {
      _photo = bytes;
      _quality = null;
    });
    await _checkQuality();
  }

  Future<void> _checkQuality() async {
    final photo = _photo;
    if (photo == null) return;
    final state = context.read<AppState>();
    setState(() => _checking = true);
    try {
      final q = await QualityService.analyze(photo, apiKey: state.geminiKey, cropKey: _crop, lang: Lang.current);
      if (!mounted) return;
      setState(() {
        _quality = q;
        if (_crop == null && q.cropKey != null) _crop = q.cropKey;
      });
      if (!q.isProduce) toast(context, tr('No vegetables found in the photo. Please retake it.'));
    } catch (e) {
      if (mounted) toast(context, '${tr('Quality check failed')}: $e');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _save() async {
    final state = context.read<AppState>();
    final user = state.user!;
    final qty = double.tryParse(_qty.text.trim());
    final price = double.tryParse(_price.text.trim());
    if (_crop == null) {
      toast(context, tr('Select the product to be added'));
      return;
    }
    if (qty == null || qty <= 0) {
      toast(context, tr('Enter the quantity of product'));
      return;
    }
    if (price == null || price <= 0) {
      toast(context, tr('Enter a price per kg'));
      return;
    }
    if (_photo == null && _existingPhoto == null) {
      {
        toast(context, tr('Capture a live photo so buyers can see your produce'));
        return;
      }
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    final harvested = DateTime(now.year, now.month, now.day).subtract(Duration(days: _harvestDaysAgo));
    final old = widget.existing;
    final p = Product(
      id: old?.id ?? state.market.newId('products'),
      farmerId: user.id,
      farmerName: user.name,
      farmerArea: user.area,
      cropKey: _crop!,
      quantityKg: qty,
      pricePerKg: price,
      createdAt: old?.createdAt ?? now.millisecondsSinceEpoch,
      grade: _grade,
      qualityScore: _quality?.score ?? old?.qualityScore ?? 0,
      unitType: _unit,
      photoBase64: _photo != null ? base64Encode(_photo!) : _existingPhoto,
      description: _desc.text.trim(),
      active: old?.active ?? true,
      ratingSum: old?.ratingSum ?? 0,
      ratingCount: old?.ratingCount ?? 0,
      harvestedAt: harvested.millisecondsSinceEpoch,
    );
    try {
      await state.market.saveProduct(p);
      if (!mounted) return;
      toast(context, old == null ? tr('Product listed. Buyers can see it now.') : tr('Listing updated'));
      if (widget.embedded) {
        setState(() {
          _crop = null;
          _photo = null;
          _quality = null;
          _qty.clear();
          _price.clear();
          _desc.clear();
          _unit = 'single';
          _harvestDaysAgo = 0;
        });
        widget.onSaved?.call();
      } else {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) toast(context, '${tr('Could not save')}: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _whiteButton({required Widget child, required VoidCallback onTap}) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        elevation: 1,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.black26),
            ),
            child: child,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final crop = _crop == null ? null : cropFor(_crop!);
    final suggestion = _crop == null ? null : PricingService.suggest(_crop!, grade: _grade);
    final qty = double.tryParse(_qty.text) ?? 0;
    final price = double.tryParse(_price.text) ?? 0;

    return Scaffold(
      appBar: FarmlinkAppBar(showBack: !widget.embedded),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          PageBand(
            title: widget.existing == null ? tr('Listings') : tr('Edit listing'),
            icon: Icons.shopping_basket_outlined,
            subtitle: tr('Add your produce in four simple steps'),
          ),
          // 1. Product
          _whiteButton(
            onTap: () async {
              final key = await pickCrop(context, selected: _crop);
              if (key != null) setState(() => _crop = key);
            },
            child: Row(
              children: [
                Text(crop?.emoji ?? '🧺', style: const TextStyle(fontSize: 26)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    crop?.name ?? tr('Select the product to be added'),
                    style: TextStyle(fontSize: 16, fontWeight: crop == null ? FontWeight.w500 : FontWeight.w700),
                  ),
                ),
                const Icon(Icons.expand_more),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // 2. Quantity
          TextField(
            controller: _qty,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: tr('Enter the quantity of product'),
              suffixText: 'kg',
              prefixIcon: const Icon(Icons.scale_outlined),
            ),
          ),
          const SizedBox(height: 12),
          // 3. Live photo
          _whiteButton(
            onTap: () => _takePhoto(),
            child: Row(
              children: [
                if (_photo != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(_photo!, width: 64, height: 64, fit: BoxFit.cover),
                  )
                else if (_existingPhoto != null)
                  ProductImage(cropKey: _crop ?? 'onion', photoBase64: _existingPhoto, size: 64, radius: 10)
                else
                  const Icon(Icons.photo_camera_outlined, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _photo == null && _existingPhoto == null
                        ? tr('Capture Live Photo for listing product')
                        : tr('Retake live photo'),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
                const Icon(Icons.add_circle_outline, size: 28),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _takePhoto(camera: false),
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: Text(tr('Choose from gallery')),
            ),
          ),
          if (_checking)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: FL.card(color: FL.quality),
              child: Row(children: [
                const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
                const SizedBox(width: 12),
                Expanded(child: Text(tr('Checking quality with AI...'))),
              ]),
            )
          else if (_quality != null)
            _QualitySummary(result: _quality!, onRetry: _checkQuality),
          const SizedBox(height: 12),
          // 4. Single or bunch
          Row(
            children: [
              Expanded(child: _unitButton('single', tr('Single Vegetable'))),
              const SizedBox(width: 12),
              Expanded(child: _unitButton('bunch', tr('All in the Bunch'))),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: tr('Your price per kg'),
              prefixText: '₹ ',
              suffixText: '/kg',
              prefixIcon: const Icon(Icons.sell_outlined),
            ),
          ),
          if (suggestion != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: FL.card(color: const Color(0xFFFFF6CF)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.auto_graph, color: FL.green),
                    const SizedBox(width: 6),
                    Text(tr('Smart Pricing'), style: const TextStyle(fontWeight: FontWeight.w800)),
                    const Spacer(),
                    ActionChip(
                      label: Text('${tr('Use')} ${rupees(suggestion.best)}'),
                      onPressed: () => setState(() => _price.text = _fmt(suggestion.best)),
                    ),
                  ]),
                  Text('${tr('Suggested range')}: ${rupees(suggestion.low)} – ${rupees(suggestion.high)} /kg',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(suggestion.reason, style: const TextStyle(fontSize: 12, color: FL.muted)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(tr('Harvested'), style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final (d, label) in [
                (0, tr('Today')),
                (1, tr('Yesterday')),
                (2, tr('2 days ago')),
                (3, tr('3+ days ago'))
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _harvestDaysAgo == d,
                  onSelected: (_) => setState(() => _harvestDaysAgo = d),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _desc,
            maxLines: 2,
            decoration: InputDecoration(
                labelText: tr('Description (optional)'), hintText: tr('e.g. Organic, no pesticides, sorted by size')),
          ),
          const SizedBox(height: 16),
          if (qty > 0 && price > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${tr('Stock value')}: ${rupees(qty * price)}  •  ${tr('You receive after 2% fee')}: ${rupees(qty * price * 0.98)}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: FL.ink, fontWeight: FontWeight.w600),
              ),
            ),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : const Icon(Icons.check),
            label: Text(widget.existing == null ? tr('List product') : tr('Save changes')),
          ),
        ],
      ),
    );
  }

  Widget _unitButton(String unit, String label) {
    final selected = _unit == unit;
    return Material(
      color: selected ? Colors.white : Colors.white.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _unit = unit),
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? FL.green : Colors.black26, width: selected ? 2 : 1),
          ),
          child: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.w800 : FontWeight.w500)),
        ),
      ),
    );
  }
}

class _QualitySummary extends StatelessWidget {
  const _QualitySummary({required this.result, required this.onRetry});
  final QualityResult result;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: FL.card(color: FL.quality),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: switch (result.grade) { 'A' => FL.accept, 'B' => FL.warn, _ => FL.decline },
            child: Text(result.grade,
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${tr('Quality')}: ${result.score}/100 • ${result.freshness}',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                if (result.defects.isNotEmpty) Text(result.defects.join(', '), style: const TextStyle(fontSize: 12)),
                Text(result.fromAI ? tr('Checked by Gemini AI') : tr('Offline estimate'),
                    style: const TextStyle(fontSize: 11, color: FL.muted)),
              ],
            ),
          ),
          IconButton(onPressed: onRetry, icon: const Icon(Icons.refresh), tooltip: tr('Check again')),
        ],
      ),
    );
  }
}
