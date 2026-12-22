class AppConfig {
  /// Free Gemini key from https://aistudio.google.com/apikey.
  /// Pass it with `--dart-define=GEMINI_API_KEY=...` or paste it in Account > AI assistant.
  static const geminiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const geminiModel = String.fromEnvironment('GEMINI_MODEL', defaultValue: 'gemini-2.5-flash');

  /// Farmlink keeps 2% of each sale as a convenience fee (paid by the farmer).
  static const convenienceFeeRate = 0.02;

  /// Doorstep pickup and delivery: a base charge plus a small per-kg charge, paid by the buyer.
  static const deliveryBase = 30.0;
  static const deliveryPerKg = 1.0;
  static const deliveryMax = 150.0;

  static double deliveryFee(double kg) {
    final fee = deliveryBase + deliveryPerKg * kg;
    return fee > deliveryMax ? deliveryMax : fee;
  }
}
