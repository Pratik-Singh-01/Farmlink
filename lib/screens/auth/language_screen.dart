import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';

/// First screen: the deck promises a simple, regional-language UI.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key, this.firstRun = false});
  final bool firstRun;

  static const languages = [
    ('en', 'English', 'Continue in English'),
    ('hi', 'हिंदी', 'हिंदी में जारी रखें'),
    ('mr', 'मराठी', 'मराठीत पुढे चला'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                const FarmlinkLogo(size: 96),
                const SizedBox(height: 28),
                const Text(
                  'Choose your language\nभाषा चुनें  •  भाषा निवडा',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: FL.ink, height: 1.4),
                ),
                const SizedBox(height: 24),
                for (final (code, name, hint) in languages)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Material(
                      color: state.lang == code ? FL.listings : FL.surface,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () async {
                          await context.read<AppState>().setLang(code);
                          if (!firstRun && context.mounted) Navigator.of(context).maybePop();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: state.lang == code ? FL.green : FL.line,
                              width: state.lang == code ? 1.8 : 1,
                            ),
                            boxShadow: state.lang == code
                                ? null
                                : [
                                    BoxShadow(
                                      color: FL.ink.withValues(alpha: 0.04),
                                      blurRadius: 20,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: state.lang == code ? FL.green : FL.subtle,
                                child: Text(name.substring(0, 1),
                                    style: TextStyle(
                                        color: state.lang == code ? Colors.white : FL.ink,
                                        fontWeight: FontWeight.w800)),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
                                    Text(hint, style: const TextStyle(color: FL.muted, fontSize: 13)),
                                  ],
                                ),
                              ),
                              Icon(
                                state.lang == code ? Icons.check_circle_rounded : Icons.arrow_forward_ios_rounded,
                                size: state.lang == code ? 22 : 17,
                                color: state.lang == code ? FL.greenDark : FL.muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
