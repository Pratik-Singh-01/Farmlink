import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../models/models.dart';
import '../screens/common/notifications_screen.dart';
import '../state/app_state.dart';

Future<T?> push<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
}

/// Brand mark: a leaf in a rounded green square, with the wordmark beside or below it.
class FarmlinkLogo extends StatelessWidget {
  const FarmlinkLogo({super.key, this.size = 44, this.showText = true, this.dark = false, this.vertical = true});
  final double size;
  final bool showText;
  final bool dark;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [FL.leaf, FL.greenDark],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [BoxShadow(color: FL.green.withValues(alpha: 0.3), blurRadius: size * 0.4, offset: Offset(0, size * 0.12))],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.eco_rounded, color: Colors.white, size: size * 0.58),
          Positioned(
            top: size * 0.16,
            right: size * 0.16,
            child: Container(
              width: size * 0.16,
              height: size * 0.16,
              decoration: const BoxDecoration(color: FL.sun, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
    if (!showText) return mark;
    final word = Column(
      crossAxisAlignment: vertical ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Farmlink',
          style: TextStyle(
            color: dark ? Colors.white : FL.ink,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            fontSize: vertical ? size * 0.36 : size * 0.48,
            height: 1.1,
          ),
        ),
        Text(
          'Direct from farm',
          style: TextStyle(
            color: dark ? Colors.white70 : FL.muted,
            fontSize: vertical ? size * 0.16 : size * 0.26,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
    return vertical
        ? Column(mainAxisSize: MainAxisSize.min, children: [mark, SizedBox(height: size * 0.18), word])
        : Row(mainAxisSize: MainAxisSize.min, children: [mark, SizedBox(width: size * 0.25), word]);
  }
}

/// Top bar: a round back button (or the logo on main tabs), a left-aligned title and the notifications bell.
class FarmlinkAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FarmlinkAppBar({super.key, this.title, this.actions = const [], this.showBack});
  final String? title;
  final List<Widget> actions;
  final bool? showBack;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final canPop = showBack ?? Navigator.of(context).canPop();
    final user = context.watch<AppState>().user;
    return Material(
      color: FL.cream,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                if (canPop)
                  RoundIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: tr('Back'),
                    onTap: () => Navigator.of(context).maybePop(),
                  )
                else
                  const FarmlinkLogo(size: 36, vertical: false),
                const SizedBox(width: 12),
                Expanded(
                  child: title == null
                      ? const SizedBox.shrink()
                      : Text(
                          title!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3),
                        ),
                ),
                ...actions,
                if (user != null) _Bell(userId: user.id),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A circular white button with a hairline border, used in the top bar.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({super.key, required this.icon, required this.onTap, this.tooltip, this.badge = 0});
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: FL.surface,
      shape: const CircleBorder(side: BorderSide(color: FL.line)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Badge(
            isLabelVisible: badge > 0,
            label: Text('$badge'),
            backgroundColor: FL.decline,
            offset: const Offset(4, -4),
            child: Icon(icon, size: 21, color: FL.ink),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class _Bell extends StatelessWidget {
  const _Bell({required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context) {
    final market = context.read<AppState>().market;
    return StreamBuilder<List<AppNotification>>(
      stream: market.notifications(userId),
      builder: (context, snap) {
        final unread = (snap.data ?? const []).where((n) => !n.read).length;
        return RoundIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: tr('Notifications'),
          badge: unread,
          onTap: () => push(context, const NotificationsScreen()),
        );
      },
    );
  }
}

/// A tinted rounded square holding an icon. [tint] is one of the FL soft colours.
class IconChip extends StatelessWidget {
  const IconChip({super.key, required this.icon, required this.tint, this.size = 44});
  final IconData icon;
  final Color tint;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(size * 0.32)),
      child: Icon(icon, color: FL.strong(tint), size: size * 0.5),
    );
  }
}

/// Dashboard action card: tinted icon, bold label, optional hint, optional count badge.
class DashboardTile extends StatelessWidget {
  const DashboardTile({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.badge = 0,
    this.subtitle,
    this.wide = false,
  });

  final String label;
  final IconData icon;
  final Color color; // soft tint
  final VoidCallback onTap;
  final int badge;
  final String? subtitle;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final badgeWidget = badge > 0
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: FL.decline, borderRadius: BorderRadius.circular(20)),
            child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
          )
        : null;
    final labelText = Text(
      label,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: -0.2, height: 1.25),
    );
    final sub = subtitle == null
        ? null
        : Text(subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: FL.strong(color), fontWeight: FontWeight.w600));

    return Material(
      color: FL.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          decoration: FL.card(),
          padding: const EdgeInsets.all(16),
          child: wide
              ? Row(
                  children: [
                    IconChip(icon: icon, tint: color),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [labelText, if (sub != null) ...[const SizedBox(height: 2), sub]],
                      ),
                    ),
                    if (badgeWidget != null) ...[badgeWidget, const SizedBox(width: 8)],
                    const Icon(Icons.chevron_right_rounded, color: FL.muted),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [IconChip(icon: icon, tint: color), const Spacer(), if (badgeWidget != null) badgeWidget],
                    ),
                    const Spacer(),
                    labelText,
                    if (sub != null) sub,
                  ],
                ),
        ),
      ),
    );
  }
}

/// Photo of a listing, or its emoji on a soft background when there is none.
class ProductImage extends StatefulWidget {
  const ProductImage({super.key, required this.cropKey, this.photoBase64, this.size = 64, this.radius = 14});
  final String cropKey;
  final String? photoBase64;
  final double size;
  final double radius;

  @override
  State<ProductImage> createState() => _ProductImageState();
}

class _ProductImageState extends State<ProductImage> {
  static final _cache = <int, Uint8List>{};
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void didUpdateWidget(ProductImage old) {
    super.didUpdateWidget(old);
    if (old.photoBase64 != widget.photoBase64) _decode();
  }

  void _decode() {
    final b64 = widget.photoBase64;
    if (b64 == null || b64.isEmpty) {
      _bytes = null;
      return;
    }
    try {
      _bytes = _cache[b64.hashCode] ??= base64Decode(b64);
    } catch (_) {
      _bytes = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final crop = cropFor(widget.cropKey);
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: _bytes != null
            ? Image.memory(_bytes!, fit: BoxFit.cover, gaplessPlayback: true)
            : DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFF0FDF4), Color(0xFFE3F5E1)],
                  ),
                ),
                child: Center(child: Text(crop.emoji, style: TextStyle(fontSize: widget.size * 0.46))),
              ),
      ),
    );
  }
}

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.name, this.radius = 22});
  final String name;
  final double radius;

  static const _tints = [FL.listings, FL.orders, FL.suggest, FL.analytics, FL.inventory, FL.negotiate];

  @override
  Widget build(BuildContext context) {
    final tint = _tints[name.hashCode.abs() % _tints.length];
    return CircleAvatar(
      radius: radius,
      backgroundColor: tint,
      child: Text(initials(name),
          style: TextStyle(fontWeight: FontWeight.w700, color: FL.strong(tint), fontSize: radius * 0.72)),
    );
  }
}

class GradeBadge extends StatelessWidget {
  const GradeBadge(this.grade, {super.key, this.onImage = false});
  final String grade;
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    if (grade.isEmpty) return const SizedBox.shrink();
    final color = switch (grade) { 'A' => FL.accept, 'B' => FL.warn, _ => FL.decline };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: onImage ? Colors.white.withValues(alpha: 0.92) : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.verified_rounded, size: 13, color: color),
        const SizedBox(width: 3),
        Text('${tr('Grade')} $grade', style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.rating, this.count, this.size = 16, this.compact = false});
  final double rating;
  final int? count;
  final double size;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final label = Flexible(
      child: Text(
        count == 0 ? tr('New') : (count == null ? rating.toStringAsFixed(1) : '${rating.toStringAsFixed(1)} ($count)'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: size * 0.8, color: FL.muted, fontWeight: FontWeight.w600),
      ),
    );
    if (compact) {
      return Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.star_rounded, size: size, color: const Color(0xFFF59E0B)),
        const SizedBox(width: 3),
        label,
      ]);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i ? Icons.star_rounded : (rating >= i - 0.5 ? Icons.star_half_rounded : Icons.star_outline_rounded),
            size: size,
            color: const Color(0xFFF59E0B),
          ),
        if (count != null) ...[const SizedBox(width: 4), label],
      ],
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      OrderStatus.placed => const Color(0xFF2563EB),
      OrderStatus.accepted => const Color(0xFF7C3AED),
      OrderStatus.pickedUp => FL.warn,
      OrderStatus.inTransit => const Color(0xFF0D9488),
      OrderStatus.delivered => FL.accept,
      OfferStatus.pending => const Color(0xFF2563EB),
      OfferStatus.ordered => FL.accept,
      _ => FL.decline,
    };
    final label = switch (status) {
      OfferStatus.pending => tr('Pending'),
      OfferStatus.ordered => tr('Ordered'),
      _ => tr(OrderStatus.label(status)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

/// Accept / Decline pair for orders and offers.
class AcceptDecline extends StatelessWidget {
  const AcceptDecline({super.key, required this.onAccept, required this.onDecline});
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.icon(
          onPressed: onAccept,
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 14)),
          icon: const Icon(Icons.check_rounded, size: 18),
          label: Text(tr('Accept')),
        ),
        OutlinedButton(
          onPressed: onDecline,
          style: OutlinedButton.styleFrom(
            foregroundColor: FL.decline,
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 14),
          ),
          child: Text(tr('Decline')),
        ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message, this.action});
  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(color: FL.subtle, shape: BoxShape.circle),
              child: Icon(icon, size: 34, color: FL.muted),
            ),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: FL.muted, fontSize: 14.5, height: 1.4)),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Large page heading with an optional subtitle and a tinted icon.
class PageBand extends StatelessWidget {
  const PageBand({super.key, required this.title, required this.icon, this.subtitle, this.tint = FL.listings});
  final String title;
  final IconData icon;
  final String? subtitle;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.15)),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: const TextStyle(color: FL.muted, fontSize: 13.5, height: 1.35)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconChip(icon: icon, tint: tint, size: 48),
        ],
      ),
    );
  }
}

/// A simple bar chart, so the app needs no chart package.
class MiniBarChart extends StatelessWidget {
  const MiniBarChart({super.key, required this.values, required this.labels, this.color = FL.green, this.height = 150});
  final List<double> values;
  final List<String> labels;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<double>(0, (m, v) => v > m ? v : m);
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        values[i] == 0
                            ? ''
                            : (values[i] >= 1000
                                ? '${(values[i] / 1000).toStringAsFixed(1)}k'
                                : values[i].toStringAsFixed(0)),
                        maxLines: 1,
                        style: const TextStyle(fontSize: 10, color: FL.muted, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      height: maxV == 0 ? 4 : 4 + (height - 64) * (values[i] / maxV),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: i == values.length - 1
                              ? [FL.leaf, FL.greenDark]
                              : [color.withValues(alpha: 0.28), color.withValues(alpha: 0.18)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(labels[i],
                          maxLines: 1,
                          style: TextStyle(
                              fontSize: 11,
                              color: i == values.length - 1 ? FL.ink : FL.muted,
                              fontWeight: i == values.length - 1 ? FontWeight.w700 : FontWeight.w500)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Grid of vegetables to pick from ("Select the product to be added").
Future<String?> pickCrop(BuildContext context, {String? selected}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.92,
      builder: (context, controller) => Column(
        children: [
          Text(tr('Select the product to be added'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.count(
              controller: controller,
              crossAxisCount: 3,
              padding: const EdgeInsets.all(16),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (final c in crops)
                  Material(
                    color: c.key == selected ? FL.listings : FL.subtle,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => Navigator.pop(context, c.key),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: c.key == selected ? FL.green : Colors.transparent, width: 1.6),
                        ),
                        padding: const EdgeInsets.all(6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(c.emoji, style: const TextStyle(fontSize: 32)),
                            const SizedBox(height: 6),
                            Text(c.name,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Asks for a number (quantity, price) in a dialog.
Future<double?> askNumber(BuildContext context, {required String title, double? initial, String suffix = ''}) {
  final ctrl = TextEditingController(
      text: initial == null ? '' : (initial == initial.roundToDouble() ? '${initial.toInt()}' : '$initial'));
  return showDialog<double>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(suffixText: suffix),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('Cancel'))),
        FilledButton(
          onPressed: () => Navigator.pop(context, double.tryParse(ctrl.text.trim())),
          style: FilledButton.styleFrom(minimumSize: const Size(90, 44)),
          child: Text(tr('Save')),
        ),
      ],
    ),
  );
}
