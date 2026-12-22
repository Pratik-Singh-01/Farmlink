import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../services/gemini_service.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../auth/language_screen.dart';
import 'market_prices_screen.dart';
import 'profit_calculator_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user!;
    final langName = switch (state.lang) { 'hi' => 'हिंदी', 'mr' => 'मराठी', _ => 'English' };
    return Scaffold(
      appBar: const FarmlinkAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: FL.hero(),
            child: Row(children: [
              PersonAvatar(name: user.name, radius: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(user.name,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.3)),
                  const SizedBox(height: 2),
                  Text('+91 ${user.phone}', style: const TextStyle(color: Colors.white70, fontSize: 13.5)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${user.isFarmer ? tr('Farmer') : tr('Buyer')} • ${user.area}',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          _section([
            _tile(Icons.translate, tr('Language'), langName, () => push(context, const LanguageScreen())),
            _tile(
                Icons.auto_awesome,
                tr('AI assistant (Gemini key)'),
                state.hasGeminiKey ? tr('Connected') : tr('Not set: offline answers only'),
                () => push(context, const AiSettingsScreen())),
          ]),
          _section([
            _tile(
                Icons.currency_rupee, tr('Market prices & MSP'), null, () => push(context, const MarketPricesScreen())),
            _tile(Icons.calculate_outlined, tr('Profit calculator'), null,
                () => push(context, const ProfitCalculatorScreen())),
          ]),
          _section([
            _tile(
              state.isCloud ? Icons.cloud_done_outlined : Icons.phone_android,
              state.isCloud ? tr('Cloud mode (Firebase)') : tr('Demo mode (data on this phone)'),
              state.isCloud
                  ? tr('Farmers and buyers share live data')
                  : tr('Run flutterfire configure to connect phones'),
              null,
            ),
            if (!state.isCloud)
              _tile(Icons.restart_alt, tr('Reset demo data'), tr('Restore the sample farmers, orders and offers'),
                  () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text(tr('Reset demo data?')),
                    content: Text(tr('Everything on this phone is replaced with the sample data.')),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Cancel'))),
                      FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Reset'))),
                    ],
                  ),
                );
                if (ok == true) await state.resetDemoData();
              }),
            _tile(Icons.info_outline, tr('About Farmlink'), 'SIH 2024 • PS 1637 • Team Farmlink (15176)',
                () => _about(context)),
          ]),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
                foregroundColor: FL.decline, side: const BorderSide(color: FL.decline), backgroundColor: Colors.white),
            onPressed: () => state.signOut(),
            icon: const Icon(Icons.logout),
            label: Text(tr('Sign out')),
          ),
        ],
      ),
    );
  }

  Widget _section(List<Widget> tiles) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: FL.card(),
        child: Material(
          type: MaterialType.transparency,
          child: Column(children: [
            for (var i = 0; i < tiles.length; i++) ...[
              tiles[i],
              if (i < tiles.length - 1) const Divider(height: 1, indent: 56),
            ],
          ]),
        ),
      );

  Widget _tile(IconData icon, String title, String? subtitle, VoidCallback? onTap) => ListTile(
        leading: IconChip(icon: icon, tint: FL.listings, size: 38),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle == null ? null : Text(subtitle, style: const TextStyle(color: FL.muted, fontSize: 12.5)),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right_rounded, color: FL.muted),
        onTap: onTap,
      );

  void _about(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Farmlink',
      applicationVersion: '1.0.0',
      applicationIcon: const FarmlinkLogo(size: 48, showText: false),
      children: [
        Text(tr(
            'Mobile app for direct market access for farmers. Smart India Hackathon 2024, problem statement 1637 (Agriculture, Food Tech & Rural Development).')),
        const SizedBox(height: 8),
        Text(tr(
            'Farmers list produce with live photos, AI quality grading and smart pricing; buyers browse, negotiate and order with doorstep delivery within 24 hours.')),
      ],
    );
  }
}

/// Paste a free Gemini key from Google AI Studio. Stored only on this device.
class AiSettingsScreen extends StatefulWidget {
  const AiSettingsScreen({super.key});

  @override
  State<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends State<AiSettingsScreen> {
  late final TextEditingController _ctrl;
  bool _testing = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _ctrl = TextEditingController(text: state.keyFromBuild ? '' : state.geminiKey);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _saveAndTest() async {
    final state = context.read<AppState>();
    await state.setGeminiKey(_ctrl.text);
    if (!state.hasGeminiKey) {
      if (mounted) toast(context, tr('Key removed. Offline answers will be used.'));
      return;
    }
    setState(() => _testing = true);
    try {
      await GeminiService(state.geminiKey).generate(
        system: 'Reply with the single word OK.',
        turns: const [GeminiTurn(true, 'Test')],
        temperature: 0,
      );
      if (mounted) toast(context, tr('Gemini connected. Kisan Mitra and the AI quality check are ready.'));
    } catch (e) {
      if (mounted) toast(context, '${tr('Key saved, but the test failed')}: $e');
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: FarmlinkAppBar(title: tr('AI assistant')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
              tr('Farmlink uses Google Gemini for the Kisan Mitra chatbot and the AI quality check. A free key is enough.'),
              style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: FL.card(color: const Color(0xFFF1F8EC)),
            child: Text(
              '${tr('How to get a free key')}:\n'
              '1. ${tr('Open aistudio.google.com/apikey and sign in with a Google account.')}\n'
              '2. ${tr('Tap "Create API key" and copy it.')}\n'
              '3. ${tr('Paste it below and tap Save & test.')}',
              style: const TextStyle(height: 1.5),
            ),
          ),
          const SizedBox(height: 16),
          if (state.keyFromBuild)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(tr('A key was built into this app with --dart-define. A key entered here replaces it.'),
                  style: const TextStyle(color: FL.accept)),
            ),
          TextField(
            controller: _ctrl,
            obscureText: _obscure,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: tr('Gemini API key'),
              prefixIcon: const Icon(Icons.key_outlined),
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text('${tr('Model')}: ${AppConfig.geminiModel} • ${tr('Saved only on this device.')}',
              style: const TextStyle(fontSize: 12, color: FL.muted)),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _testing ? null : _saveAndTest,
            icon: _testing
                ? const SizedBox(
                    width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : const Icon(Icons.check),
            label: Text(tr('Save & test')),
          ),
          if (state.hasGeminiKey && !state.keyFromBuild)
            TextButton(
              onPressed: () {
                _ctrl.clear();
                _saveAndTest();
              },
              child: Text(tr('Remove key')),
            ),
        ],
      ),
    );
  }
}
