import 'package:farmlink/app.dart';
import 'package:farmlink/data/local_repository.dart';
import 'package:farmlink/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('first run asks for a language, then shows sign-in', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repo = await LocalRepository.open();
    final state = AppState(repo: repo);
    await state.init();

    await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: const FarmlinkApp()));
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Farmer'), findsOneWidget);
  });
}
