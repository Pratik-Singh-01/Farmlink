import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../services/pricing_service.dart';
import '../../services/quality_service.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../common/account_screen.dart';
import 'add_product_screen.dart';

/// "Check estimate Quality (Using AI)": photo in, grade A/B/C out.
class QualityCheckScreen extends StatefulWidget {
  const QualityCheckScreen({super.key});

  @override
  State<QualityCheckScreen> createState() => _QualityCheckScreenState();
}

class _QualityCheckScreenState extends State<QualityCheckScreen> {
  Uint8List? _photo;
  QualityResult? _result;
  String? _crop;
  bool _busy = false;

  Future<void> _capture({bool camera = true}) async {
    final bytes = await capturePhoto(context, camera: camera);
    if (bytes == null) return;
    setState(() {
      _photo = bytes;
      _result = null;
    });
    await _analyze();
  }

  Future<void> _analyze() async {
    final photo = _photo;
    if (photo == null) return;
    final key = context.read<AppState>().geminiKey;
    setState(() => _busy = true);
    try {
      final r = await QualityService.analyze(photo, apiKey: key, cropKey: _crop, lang: Lang.current);
      if (!mounted) return;
      setState(() {
        _result = r;
        _crop ??= r.cropKey;
      });
    } catch (e) {
      if (mounted) toast(context, '${tr('Quality check failed')}: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasKey = context.watch<AppState>().hasGeminiKey;
    final r = _result;
    final crop = _crop == null ? null : cropFor(_crop!);
    return Scaffold(
      appBar: const FarmlinkAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          PageBand(
                tint: FL.quality,
            title: tr('Check estimate Quality'),
            icon: Icons.memory,
            subtitle: tr('Take a clear photo in daylight. The AI grades it like a mandi trader.'),
          ),
          if (!hasKey)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: FL.card(color: const Color(0xFFFFF8E1)),
              child: Row(children: [
                const Icon(Icons.key_outlined, color: FL.warn),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(
                        tr('No Gemini key yet: you will get a rough offline estimate. Add a free key for the full AI check.'),
                        style: const TextStyle(fontSize: 13))),
                TextButton(onPressed: () => push(context, const AiSettingsScreen()), child: Text(tr('Add key'))),
              ]),
            ),
          GestureDetector(
            onTap: _busy ? null : () => _capture(),
            child: Container(
              height: 260,
              decoration: FL.card(),
              clipBehavior: Clip.antiAlias,
              child: _photo != null
                  ? Stack(fit: StackFit.expand, children: [
                      Image.memory(_photo!, fit: BoxFit.cover),
                      if (_busy)
                        Container(
                          color: Colors.black45,
                          alignment: Alignment.center,
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            const CircularProgressIndicator(color: Colors.white),
                            const SizedBox(height: 12),
                            Text(tr('Checking quality with AI...'), style: const TextStyle(color: Colors.white)),
                          ]),
                        ),
                    ])
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.photo_camera_outlined, size: 64, color: FL.muted),
                        const SizedBox(height: 8),
                        Text(tr('Tap to capture a live photo'), style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
                onPressed: _busy
                    ? null
                    : () async {
                        final key = await pickCrop(context, selected: _crop);
                        if (key != null) setState(() => _crop = key);
                      },
                icon: Text(crop?.emoji ?? '🧺'),
                label: Text(crop?.name ?? tr('Which vegetable?')),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
              onPressed: _busy ? null : () => _capture(camera: false),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(tr('Gallery')),
            ),
          ]),
          if (r != null) ...[
            const SizedBox(height: 16),
            _ResultCard(result: r, cropKey: _crop),
            const SizedBox(height: 12),
            if (r.isProduce)
              FilledButton.icon(
                onPressed: () => push(
                  context,
                  AddProductScreen(initialPhoto: _photo, initialQuality: r),
                ),
                icon: const Icon(Icons.sell_outlined),
                label: Text(tr('List this produce')),
              ),
            TextButton.icon(
                onPressed: _busy ? null : _analyze, icon: const Icon(Icons.refresh), label: Text(tr('Check again'))),
          ],
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.cropKey});
  final QualityResult result;
  final String? cropKey;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final color = switch (r.grade) { 'A' => FL.accept, 'B' => FL.warn, _ => FL.decline };
    final price = cropKey == null ? null : PricingService.suggest(cropKey!, grade: r.grade);
    if (!r.isProduce) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: FL.card(),
        child: Text(tr('No vegetables found in the photo. Please retake it.')),
      );
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: FL.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Text(r.grade,
                    style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${tr('Grade')} ${r.grade} • ${r.score}/100',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    Text(r.freshness, style: const TextStyle(fontSize: 15)),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                          value: r.score / 100,
                          minHeight: 8,
                          color: color,
                          backgroundColor: color.withValues(alpha: 0.15)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _line(Icons.timer_outlined, '${tr('Shelf life')}: ~${r.shelfLifeDays} ${tr('days')}'),
          if (r.defects.isNotEmpty)
            _line(Icons.report_gmailerrorred_outlined, '${tr('Issues')}: ${r.defects.join(', ')}'),
          if (price != null)
            _line(Icons.sell_outlined, '${tr('Suggested price')}: ${rupees(price.low)} – ${rupees(price.high)}/kg'),
          if (r.advice.isNotEmpty) _line(Icons.tips_and_updates_outlined, r.advice),
          const SizedBox(height: 6),
          Text(
            r.note ?? (r.fromAI ? tr('Checked by Gemini AI') : tr('Offline estimate')),
            style: const TextStyle(fontSize: 11, color: FL.muted),
          ),
        ],
      ),
    );
  }

  Widget _line(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: FL.green),
            const SizedBox(width: 8),
            Expanded(child: Text(text)),
          ],
        ),
      );
}
