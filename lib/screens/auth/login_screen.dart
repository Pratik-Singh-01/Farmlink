import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/seed.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import 'language_screen.dart';

/// The deck's "Simplified app login": name, phone, village and role.
/// No email, no documents, so a farmer can start selling in a minute.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _area = TextEditingController();
  String _role = 'farmer';
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _area.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final phone = _phone.text.replaceAll(RegExp(r'\D'), '');
    final user = AppUser(
      id: '${_role == 'farmer' ? 'f' : 'b'}_$phone',
      name: _name.text.trim(),
      phone: phone,
      role: _role,
      area: _area.text.trim(),
    );
    try {
      await context.read<AppState>().signIn(user);
    } catch (e) {
      if (mounted) toast(context, '${tr('Could not sign in')}: $e');
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _demo(AppUser u) async {
    setState(() => _busy = true);
    try {
      await context.read<AppState>().signIn(u);
    } catch (e) {
      if (mounted) toast(context, '${tr('Could not sign in')}: $e');
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => push(context, const LanguageScreen()),
                      icon: const Icon(Icons.translate),
                      label: Text(tr('Language')),
                    ),
                  ),
                  const FarmlinkLogo(size: 84),
                  const SizedBox(height: 12),
                  Text(
                    tr('Sell your harvest directly to buyers. No middlemen.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: FL.muted),
                  ),
                  const SizedBox(height: 20),
                  Text(tr('I am a'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _roleCard('farmer', Icons.agriculture, tr('Farmer'), tr('I grow and sell'))),
                      const SizedBox(width: 12),
                      Expanded(child: _roleCard('buyer', Icons.storefront, tr('Buyer'), tr('I buy vegetables'))),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration:
                        InputDecoration(labelText: tr('Your name'), prefixIcon: const Icon(Icons.person_outline)),
                    validator: (v) => (v == null || v.trim().length < 2) ? tr('Please enter your name') : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: InputDecoration(
                      labelText: tr('Mobile number'),
                      prefixIcon: const Icon(Icons.phone_outlined),
                      prefixText: '+91 ',
                      counterText: '',
                    ),
                    validator: (v) {
                      final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                      return RegExp(r'^[6-9]\d{9}$').hasMatch(digits)
                          ? null
                          : tr('Enter a valid 10-digit mobile number');
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _area,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: _role == 'farmer' ? tr('Village / taluka') : tr('Area / locality'),
                      prefixIcon: const Icon(Icons.place_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? tr('Please enter your location') : null,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                        : Text(tr('Continue')),
                  ),
                  const SizedBox(height: 24),
                  Row(children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(tr('or try the demo'), style: const TextStyle(color: FL.muted)),
                    ),
                    const Expanded(child: Divider()),
                  ]),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : () => _demo(DemoUsers.farmer),
                    icon: const Icon(Icons.agriculture),
                    label: Text('${tr('Demo farmer')}: ${DemoUsers.farmer.name}'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : () => _demo(DemoUsers.buyer),
                    icon: const Icon(Icons.storefront),
                    label: Text('${tr('Demo buyer')}: ${DemoUsers.buyer.name}'),
                  ),
                  const SizedBox(height: 20),
                  _ModeNote(cloud: state.isCloud, error: state.startupError),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleCard(String role, IconData icon, String title, String hint) {
    final selected = _role == role;
    return Material(
      color: selected ? FL.listings : FL.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() => _role = role),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? FL.green : FL.line, width: selected ? 1.8 : 1),
          ),
          child: Column(
            children: [
              IconChip(icon: icon, tint: selected ? Colors.white : FL.subtle, size: 48),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: -0.2)),
              const SizedBox(height: 2),
              Text(hint, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: FL.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeNote extends StatelessWidget {
  const _ModeNote({required this.cloud, this.error});
  final bool cloud;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final tint = cloud ? FL.orders : FL.analytics;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: FL.card(color: tint, radius: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(cloud ? Icons.cloud_done_outlined : Icons.phone_android_rounded, color: FL.strong(tint), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              error != null
                  ? '${tr('Could not connect to the database')}: $error'
                  : cloud
                      ? tr('Cloud mode: connected to Firebase. Farmers and buyers on different phones see each other.')
                      : tr(
                          'Demo mode: data is saved on this phone. Set up Firebase to connect farmers and buyers on different phones.'),
              style: const TextStyle(fontSize: 12.5, color: FL.ink, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
