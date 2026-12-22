import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../common/chatbot_screen.dart';
import 'product_detail_screen.dart';

/// Buyer home: "Browse Vegetables" straight from the farms.
class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  String _query = '';
  String? _crop;
  String _sort = 'new'; // new | price | rating

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user!;
    return Scaffold(
      appBar: const FarmlinkAppBar(),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'assistant',
        onPressed: () => push(context, const ChatbotScreen()),
        icon: const Icon(Icons.support_agent_rounded),
        label: Text(tr('Ask Kisan Mitra')),
      ),
      body: StreamBuilder<List<Product>>(
        stream: state.market.marketProducts(),
        builder: (context, snap) {
          final all = snap.data ?? const <Product>[];
          var list = all.where((p) {
            if (_crop != null && p.cropKey != _crop) return false;
            if (_query.isEmpty) return true;
            final c = cropFor(p.cropKey);
            final q = _query.toLowerCase();
            return c.en.toLowerCase().contains(q) ||
                c.hi.contains(q) ||
                c.mr.contains(q) ||
                p.farmerName.toLowerCase().contains(q) ||
                p.farmerArea.toLowerCase().contains(q);
          }).toList();
          if (_sort == 'price') list.sort((a, b) => a.pricePerKg.compareTo(b.pricePerKg));
          if (_sort == 'rating') list.sort((a, b) => b.rating.compareTo(a.rating));
          final available = all.map((p) => p.cropKey).toSet();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${tr('Namaste')}, ${user.name.split(' ').first} 👋',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
                      const SizedBox(height: 2),
                      Text(tr('Fresh from farms near Pune, delivered within 24 hours'),
                          style: const TextStyle(color: FL.muted, fontSize: 13.5)),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (v) => setState(() => _query = v.trim()),
                        decoration: InputDecoration(
                          hintText: tr('Search vegetables, farmers or villages'),
                          prefixIcon: const Icon(Icons.search_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 92,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                    children: [
                      _cropChip(null, '🧺', tr('All')),
                      for (final c in crops.where((c) => available.contains(c.key))) _cropChip(c.key, c.emoji, c.name),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Row(
                    children: [
                      Text('${list.length} ${tr('listings')}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          child: Row(
                            children: [
                              for (final (key, label) in [
                                ('new', tr('Newest')),
                                ('price', tr('Price')),
                                ('rating', tr('Rating'))
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(left: 6),
                                  child: ChoiceChip(
                                    label: Text(label, style: const TextStyle(fontSize: 12)),
                                    selected: _sort == key,
                                    visualDensity: VisualDensity.compact,
                                    onSelected: (_) => setState(() => _sort = key),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!snap.hasData)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              else if (list.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(icon: Icons.search_off, message: tr('Nothing matches. Try another vegetable.')),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 240,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.66,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => ProductCard(product: list[i]),
                      childCount: list.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _cropChip(String? key, String emoji, String label) {
    final selected = _crop == key;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => setState(() => _crop = key),
        child: Container(
          width: 74,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? FL.listings : FL.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? FL.green : FL.line, width: selected ? 1.5 : 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 2),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? FL.greenDark : FL.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final crop = cropFor(p.cropKey);
    final saving = crop.retailRate - p.pricePerKg;
    return Material(
      color: FL.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => push(context, ProductDetailScreen(productId: p.id)),
        child: Ink(
          decoration: FL.card(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    LayoutBuilder(
                      builder: (context, c) =>
                          ProductImage(cropKey: p.cropKey, photoBase64: p.photoBase64, size: c.maxWidth, radius: 19),
                    ),
                    if (p.grade.isNotEmpty) Positioned(top: 8, left: 8, child: GradeBadge(p.grade, onImage: true)),
                    if (p.unitType == 'bunch')
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(tr('Bunch'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(crop.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: -0.2)),
                    const SizedBox(height: 1),
                    Row(
                      children: [
                        Text('${rupees(p.pricePerKg)}/kg',
                            style: const TextStyle(color: FL.greenDark, fontWeight: FontWeight.w800, fontSize: 15)),
                        const SizedBox(width: 6),
                        if (saving > 0)
                          Flexible(
                            child: Text(rupees(crop.retailRate),
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    decoration: TextDecoration.lineThrough, color: FL.muted, fontSize: 12)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    StarRating(rating: p.rating, count: p.ratingCount, size: 13),
                    const SizedBox(height: 2),
                    Text('${p.farmerName} • ${p.farmerArea.split(',').first}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11.5, color: FL.muted)),
                    Text('${kg(p.quantityKg)} ${tr('available')}',
                        style: const TextStyle(fontSize: 11.5, color: FL.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
